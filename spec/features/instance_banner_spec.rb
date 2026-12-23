require "spec_helper"

feature "Instance banner" do
  let(:pool) { FactoryBot.create(:inventory_pool) }
  let(:user) do
    FactoryBot.create(:user, is_admin: true, admin_protected: true,
      is_system_admin: true, system_admin_protected: true).tap do |u|
      FactoryBot.create(:access_right, user: u, inventory_pool: pool,
        role: :inventory_manager)
      FactoryBot.create(:procurement_admin, user: u)
    end
  end

  let(:app_paths) do
    ["/my/auth-info",
      "/admin/",
      "/borrow/",
      "/manage/#{pool.id}/daily",
      "/inventory/#{pool.id}/list",
      "/lending/#{pool.id}/",
      "/procure/"]
  end

  def set_banner(text)
    database[:system_and_security_settings].update(instance_banner_text: text)
  end

  def sign_in
    visit "/sign-in"
    within(".ui-form-signin") do
      fill_in "user", with: user.email
      find('button[type="submit"]').click
    end
    within(".ui-form-signin") do
      fill_in "password", with: "password"
      find('button[type="submit"]').click
    end
    wait_until { !current_path.start_with?("/sign-in") }
  end

  def expect_banner(path)
    expect(page).to have_css("#leihs-instance-banner", text: "STAGING", count: 1),
      "no single banner on #{path}"
    expect(page).to have_css("meta[name='robots'][content='noindex,nofollow']",
      visible: false)
  end

  scenario "no banner anywhere when the text is not set" do
    user
    sign_in
    app_paths.each do |path|
      visit path
      expect(page).not_to have_css("#leihs-instance-banner"), "banner on #{path}"
    end
  end

  scenario "banner on the sign-in page and in every app when set" do
    user
    set_banner "STAGING"

    visit "/sign-in"
    expect_banner "/sign-in"

    sign_in
    app_paths.each do |path|
      visit path
      expect_banner path
    end
  end
end
