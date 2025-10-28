import 'package:email_otp/email_otp.dart';

class EmailOTPHelper {
  static EmailOTP configureEmailOTP() {
    EmailOTP emailOTP = EmailOTP();

    EmailOTP.config(
      appName: 'QNav',
      otpType: OTPType.numeric,
      otpLength: 4,
      emailTheme: EmailTheme.v2,
    );

    EmailOTP.setSMTP(
      host: 'smtp.gmail.com',
      emailPort: EmailPort.port587,
      secureType: SecureType.tls,
      username: 'aizadayandayan70@gmail.com',
      password: 'svxgqnoukzcfyzkr',
    );

    return emailOTP;
  }
}
