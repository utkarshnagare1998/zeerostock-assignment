import 'package:googleapis_auth/auth_io.dart';

class GetServerKey {
  Future<String> getServerKeyToken() async {
    final scopes = [
      'https://www.googleapis.com/auth/userinfo.email',
      'https://www.googleapis.com/auth/firebase.database',
      'https://www.googleapis.com/auth/firebase.messaging',
    ];

    final client = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson({
        "type": "service_account",
        "project_id": "office-book-app",
        "private_key_id": "8017140ba6d52384529e2d48cf69957544805d87",
        "private_key":
            "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC6WByCxDMROM9o\nTG6RCaOYpqrFd5eN1fUy1niLNKd2jwHDlccyt6QDDb7oxD3R+a6T4oO5kkBDx8iA\nocAgtbujP8ffNQload1EppgCBEYCxCkRqHYwHHjkw3X5px1+dtRzc1tfmAukXsVl\n26OHgPUsU8WPwYNB0RveGZNMDuQWPL19gqRuQxp6UZFHaJlkH63+jPpQWaABz5/h\nZjFi7W46lw5MfAwvrNgvGV6RR1CDfihHbcj0AIgiPvsEuZKrFdRTh61BjeE43wcD\nZfLmRpM91ShE2lCStyudLuQEJC5usleTSYWLys4JvfS4zhe5ZpAEsBQG3zBBX+8d\nh5mm05WXAgMBAAECggEAC/PU4v+0tYPAV1SiZEPgWM1FTOSOiwwl7dHbP4qWvJW7\nAOby36pEfJGoJNlZjHCzJaHfiHVSEUbs8cXuQ0Avk0QRt5vOSQKUAnBGdcf9DvZd\ncALZ5Id0VbAX5CCNABdH1J6Z8M1u3xHZIDRwuSNTa+QfsEiITnNxkdMaze5yljPJ\nFhhJEqU6Y0xrWcSM22S9jXi3iLWtVbvqcYvYvEQcSlIuXX+duduyiZULqr+72IOd\nTSiv+rjHjtmQPXCU4e/DX+kqFe2ShSlRDg0af3l1zZPZKFzAamqp2Q0mKoCxDMCk\nEMSan6eL30fVkcJr4JWH4UiXe0INr8f+PQVveRhnOQKBgQDrqcqbCy39uAryV041\ntRwL3SvH9JMJF0iyQLhM8EJxzRXB6/F+BvDeK4jUGIHDuwyf+Ybtf91+1hmFzNfZ\nMz+St0U867JSKtObO9WqNENOjm+Tbagu5ZCtaMqlXky7EVZSbFwMaFdCs1QMSJdY\nfNao251wL5/beBHNbmX4yBCVHQKBgQDKbMbN/oUAocmoH05WxsTj3kr9C7NiHJyO\nk5F506tg4psZHpapG8xA0ptTP6oWuZOLtUn+JCuqvlhia6gs5sa6dEwPpGCoPiUG\nr0u39rB4FO/hHTxGTqFFHm1tYPP1W4K+KMZU7aWNEtVdFcdyBBqfmElh5WeB+89m\nLK9PjsSbQwKBgA7hN6O2fv7oIfjPPmbxuoWdP2huruICEFsA7yIcgXWCB3+pECRu\n98JvaUJLEdZz9wYa0UQpsKiTiCUEnBRgwgDXhY2lLCs3/QhuLL2Ec0OAhtb+M4JS\niGIKndD3NU0SeSrXILC/3dKeVA46fyPdLgiXZUdyGlvXJviboeClcTaZAoGAM2Cs\njPg+1cw6nLtlbM0CiDuRmOxxWUOd0OpPkDZTV0Hsz9FduApgK0vJNLYB+8aaVmlr\nIGAZ3Tp2wHRGuS7R3d1KuOWlys4LI8k2VLj+TVwzDlYXSFkIwbxZVdu3z9ysMIu0\n2zV+QXI4SWoPtzancz550akiPnGlUG+jB3RbHnUCgYEA5GKQgOC8zisbc89HFue6\nrQj0aUAkgHz3dEaDsHQGejWSmxsE8EG/PQJChlRZg0pV1IIaGZuCTCWnSLCwO5MZ\n9hUu97cmHie/cjmkoJhus8BO46mXTDX/AXfL4SBb9aLmzIrtJtBWD1thfUclfhL8\nAUWUKJ9X5sB3F+Yrbw68dwo=\n-----END PRIVATE KEY-----\n",
        "client_email":
            "firebase-adminsdk-fbsvc@office-book-app.iam.gserviceaccount.com",
        "client_id": "113768314882265454181",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url":
            "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url":
            "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40office-book-app.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com"
      }),
      scopes,
    );
    final accessServerKey = client.credentials.accessToken.data;
    return accessServerKey;
  }
}
