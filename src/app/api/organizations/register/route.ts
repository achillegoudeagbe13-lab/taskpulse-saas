import { NextResponse } from 'next/server';

export async function POST() {
  return NextResponse.json(
    { error: 'Inscription désactivée' },
    { status: 403 }
  );
}
