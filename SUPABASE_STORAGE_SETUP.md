# BOZOR TJ — Supabase Storage migration

The app keeps Firebase Authentication and Firestore. Supabase Storage is used for new listing photos and story media.

## 1. Trust Firebase Auth in Supabase

In the Supabase dashboard, open **Authentication → Third-Party Auth → Add integration → Firebase** and enter Firebase project ID:

`bozor-tj-113bd`

Save the integration. This lets Supabase verify Firebase ID tokens. The app sends the signed-in Firebase user's ID token through the Supabase client's `accessToken` callback.

## 2. Apply Storage bucket and RLS settings

Open **SQL Editor → New query**, paste the complete contents of `supabase/storage-policies.sql`, and run it.

This migration:
- Uses the existing `listing-images` bucket.
- Makes the bucket public for marketplace image/video URLs. Anyone with a media URL can view it; do not upload private documents or personal files.
- Allows uploads only for a valid Firebase token from project `bozor-tj-113bd`, and only into `listings/{own-uid}/...` or `stories/{own-uid}/...`.
- Sets a 20 MB maximum and an explicit image/video MIME allowlist.
- Removes only old Storage policies whose expressions mention this bucket, then adds the owner-folder upload policy.

## 3. Deploy and test

After the Firebase third-party integration and SQL migration are saved, merge the Storage migration pull request. Test a listing with one photo and a story upload. Existing Firebase Authentication and Firestore listing/story records remain in place.

Never put a Supabase secret/service-role key in the browser or repository.
