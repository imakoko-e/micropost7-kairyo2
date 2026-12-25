# frozen_string_literal: true

# Google ログイン（OmniAuth）から戻ってきたときの処理
class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  # google_oauth2 アクションのときだけは、CSRFチェックをスキップ
  skip_before_action :verify_authenticity_token, only: :google_oauth2

  def google_oauth2
    @user = User.from_google_omniauth(request.env['omniauth.auth'])

    # Google 側でメールアドレスが未確認のときは nil が返る
    if @user
      sign_in_and_redirect @user, event: :authentication
      flash[:notice] = "Googleログインに成功しました"
    else
      redirect_to new_user_registration_url, alert: "Googleログインに失敗しました"
    end
  end

  def failure
    redirect_to root_path, alert: 'Googleアカウントでの認証に失敗しました。'
  end
end
