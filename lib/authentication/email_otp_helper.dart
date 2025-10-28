import 'package:email_otp/email_otp.dart';

class EmailOTPHelper {
  static EmailOTP configureEmailOTP() {
    EmailOTP emailOTP = EmailOTP();

    EmailOTP.config(otpType: OTPType.numeric, otpLength: 4);
    EmailOTP.setTemplate(
      template: '''
    <div style="background-color: #f4f4f4; padding: 20px; font-family: Arial, sans-serif;">
      <div style="background-color: #fff; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);">
        <h1 style="color: #333;">{{appName}}</h1>
        <p style="color: #333;">Your OTP is <strong>{{otp}}</strong></p>
        <p style="color: #333;">This OTP is valid for 5 minutes.</p>
        <p style="color: #333;">Thank you for using our service.</p>
      </div>
    </div>
    ''',
    );

    EmailOTP.setSMTP(
      host: 'smtp.gmail.com',
      emailPort: EmailPort.port587,
      secureType: SecureType.tls,
      username: 'yhemzabao09@gmail.com',
      password: 'gbduvssjihqwyjti',
    );

    return emailOTP;
  }
}
