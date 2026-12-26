require 'rails_helper'

RSpec.describe 'Google ログイン', type: :request do
  let(:email) { 'google-user@example.com' }
  let(:email_verified) { true }

  # Google から返ってくる情報の見本。本物の Google にはつながない
  let(:google_auth) do
    OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: '1234567890',
      info: {
        email: email,
        email_verified: email_verified,
        name: '花子 山田',
        first_name: '花子',
        last_name: '山田'
      }
    )
  end

  before do
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth
    ActionMailer::Base.deliveries.clear
  end

  # ほかのスペックに影響しないように、元に戻す
  after do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end

  describe 'GET /users/auth/google_oauth2/callback' do
    context '初めてのユーザーの場合' do
      it 'ユーザーを作り、ログインさせること' do
        expect { get user_google_oauth2_omniauth_callback_path }.to change(User, :count).by(1)

        user = User.find_by(email: email)
        expect(user.provider).to eq 'google_oauth2'
        expect(user.uid).to eq '1234567890'
        expect(controller.current_user).to eq user
      end

      it 'Google の名前を取り込むこと' do
        get user_google_oauth2_omniauth_callback_path

        user = User.find_by(email: email)
        expect(user.last_name).to eq '山田'
        expect(user.first_name).to eq '花子'
        expect(user.name).to eq '山田 花子'
      end

      it 'メールを確認済みにし、確認のメールを送らないこと' do
        get user_google_oauth2_omniauth_callback_path

        expect(User.find_by(email: email).confirmed?).to eq true
        expect(ActionMailer::Base.deliveries).to be_empty
      end
    end

    # Google アカウントは姓を登録しなくても作れる。そのとき last_name は送られてこない
    context '姓が登録されていない Google アカウントで、初めてログインした場合' do
      before do
        google_auth.info.name = '花子'
        google_auth.info.delete(:last_name)
      end

      it '姓を空にしてユーザーを作り、ログインさせること' do
        expect { get user_google_oauth2_omniauth_callback_path }.to change(User, :count).by(1)

        user = User.find_by(email: email)
        expect(user.name).to eq '花子'
        expect(user.first_name).to eq '花子'
        expect(user.last_name).to eq ''
        expect(controller.current_user).to eq user
      end
    end

    context '同じメールアドレスの確認済みユーザーがいる場合' do
      let!(:user) { create(:user, email: email, password: 'password123', password_confirmation: 'password123') }

      it '新しく作らず、そのユーザーでログインさせること' do
        expect { get user_google_oauth2_omniauth_callback_path }.not_to change(User, :count)
        expect(controller.current_user).to eq user
      end

      it '元のパスワードが使えるままであること' do
        get user_google_oauth2_omniauth_callback_path
        expect(user.reload.valid_password?('password123')).to eq true
      end

      it 'アプリで変えた名前を、Google の名前で上書きしないこと' do
        user.update!(last_name: '鈴木', first_name: '一郎')
        get user_google_oauth2_omniauth_callback_path

        user.reload
        expect(user.last_name).to eq '鈴木'
        expect(user.first_name).to eq '一郎'
        expect(user.name).to eq '鈴木 一郎'
      end
    end

    # 他人が先に登録しておいたアカウントを、本人が Google ログインで有効にしてしまう場合に備える
    context '同じメールアドレスの未確認ユーザーがいる場合' do
      let!(:user) do
        create(:user, :unconfirmed, email: email, password: 'password123', password_confirmation: 'password123')
      end

      it '確認済みにしてログインさせること' do
        get user_google_oauth2_omniauth_callback_path
        expect(user.reload.confirmed?).to eq true
        expect(controller.current_user).to eq user
      end

      it '登録時のパスワードを使えなくすること' do
        get user_google_oauth2_omniauth_callback_path
        expect(user.reload.valid_password?('password123')).to eq false
      end

      it '登録時の名前を、Google の名前に置き換えること' do
        user.update!(last_name: '鈴木', first_name: '一郎')
        get user_google_oauth2_omniauth_callback_path
        expect(user.reload.name).to eq '山田 花子'
      end
    end

    context 'Google 側でメールアドレスが未確認の場合' do
      let(:email_verified) { false }

      it 'ユーザーを作らず、登録画面へ移してメッセージを出すこと' do
        expect { get user_google_oauth2_omniauth_callback_path }.not_to change(User, :count)

        expect(response).to redirect_to(new_user_registration_url)
        expect(flash[:alert]).to eq 'Googleログインに失敗しました'
        expect(controller.current_user).to be_nil
      end
    end

    context 'Google の画面で認証に失敗した場合' do
      let(:google_auth) { :access_denied }

      it 'トップへ移してメッセージを出すこと' do
        get user_google_oauth2_omniauth_callback_path

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq 'Googleアカウントでの認証に失敗しました。'
      end
    end
  end
end
