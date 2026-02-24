import { signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { doc, getDoc } from 'firebase/firestore';
import { auth, db } from './firebase';

export async function loginAdmin(email: string, password: string) {
  const cred = await signInWithEmailAndPassword(auth, email, password);
  // admin 권한 체크
  const adminDoc = await getDoc(doc(db, 'admins', cred.user.uid));
  if (!adminDoc.exists()) {
    await signOut(auth);
    throw new Error('관리자 권한이 없습니다');
  }
  return cred.user;
}

export function logoutAdmin() {
  return signOut(auth);
}
