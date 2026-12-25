require 'rails_helper'

# 各画面のボタンから Google ログインへ進めること
RSpec.describe 'Google ログインのボタン', type: :system do
  before do
    driven_by(:rack_test)
    # 本物の Google にはつながず、すぐに見本の情報を返す
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: '1234567890',
      info: {
        email: 'google-user@example.com',
        email_verified: true,
        name: '花子 山田',
        first_name: '花子',
        last_name: '山田'
      }
    )
  end

  # ほかのスペックに影響しないように、元に戻す
  after do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end

  it 'トップ画面のボタンからログインできること' do
    visit root_path
    click_button 'Googleでログイン'
    expect(page).to have_content 'Googleログインに成功しました'
  end

  it 'ログイン画面のボタンからログインできること' do
    visit new_user_session_path
    click_button 'Googleでログイン'
    expect(page).to have_content 'Googleログインに成功しました'
  end

  it '登録画面の下のボタンからログインできること' do
    visit new_user_registration_path
    click_button 'Googleアカウントでログイン'
    expect(page).to have_content 'Googleログインに成功しました'
  end
end
