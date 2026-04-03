import { NextResponse } from 'next/server';
import bcrypt from 'bcryptjs';
import pool, { ensureUserTable } from '@/lib/db';

export async function POST(request: Request) {
  try {
    const { name, email, password } = await request.json();

    if (!name || !email || !password) {
      return NextResponse.json({ message: 'Missing fields' }, { status: 400 });
    }

    await ensureUserTable();

    const [existing]: [any, any] = await pool.query('SELECT * FROM User WHERE email = ?', [email]);
    if (existing && existing.length > 0) {
      return NextResponse.json({ message: 'User already exists' }, { status: 400 });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const userId = crypto.randomUUID();
    await pool.query(
      'INSERT INTO User (id, name, email, password) VALUES (?, ?, ?, ?)',
      [userId, name, email, hashedPassword]
    );

    return NextResponse.json({ message: 'User registered successfully', userId }, { status: 201 });
  } catch (error: any) {
    console.error('Registration error:', error);
    return NextResponse.json({ message: 'Internal server error' }, { status: 500 });
  }
}
