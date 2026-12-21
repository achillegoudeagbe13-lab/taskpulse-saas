import { NextResponse } from 'next/server';
import bcrypt from 'bcryptjs';
import { z } from 'zod';
import { createSession, publicUser, syncPlatformRole } from '../../../../lib/auth';
import { prisma } from '../../../../lib/prisma';
import { writeAudit } from '../../../../lib/audit';
import { RATE_LIMITS, checkRateLimit, clientIp } from '../../../../lib/rate-limit';

const loginSchema = z.object({
  email: z.string().trim().min(1, { message: "L'email est requis." }).email({ message: "Format d'email invalide." }),
  password: z.string().min(1, { message: "Le mot de passe est requis." }),
});

export async function POST(request: Request) {
  // Anti brute-force : 10 tentatives / 5 min par IP (identifiants corrects ou non).
  const limited = checkRateLimit(RATE_LIMITS.login, clientIp(request), request);
  if (limited) return limited;
  try {
    const input = loginSchema.parse(await request.json());
    const email = input.email.toLowerCase();
    const user = await prisma.user.findUnique({
      where: { email },
      include: {
        department: true,
        profile: true,
        memberships: { include: { organization: true }, orderBy: { createdAt: 'asc' } },
      },
    });

    if (!user || user.status !== 'ACTIF' || !(await bcrypt.compare(input.password, user.passwordHash))) return NextResponse.json({ error: 'Identifiants incorrects.' }, { status: 401 });

    // Rôle plateforme attribué côté serveur via TASKPULSE_ADMIN_EMAIL.
    const platformRole = await syncPlatformRole(user);

    await prisma.user.update({
      where: { id: user.id },
      data: {
        lastLoginAt: new Date(),
        // Organisation active par défaut = première membership si non définie.
        ...(user.activeOrganizationId ? {} : { activeOrganizationId: user.memberships[0]?.organizationId ?? null }),
      },
    });
    await createSession(user.id);
    await writeAudit(user.id, 'CONNEXION', 'Session', user.id);
    return NextResponse.json({ user: publicUser({ ...user, platformRole }) });
  } catch (err: unknown) {
    if (err instanceof z.ZodError) {
      return NextResponse.json(
        {
          error: 'Requête de connexion invalide.',
          details: err.issues.map((issue) => ({
            champ: issue.path.join('.'),
            message: issue.message,
          })),
        },
        { status: 400 },
      );
    }
    if (err instanceof SyntaxError && err.message) {
      return NextResponse.json({ error: 'Format JSON invalide.' }, { status: 400 });
    }
    console.error('Erreur lors de la connexion :', err);
    return NextResponse.json({ error: 'Erreur serveur lors de la connexion.' }, { status: 500 });
  }
}