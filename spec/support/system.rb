# system spec（ブラウザでの操作の確認）の設定。ブラウザは headless（画面を出さない）の Chrome を、Cuprite（CDP で直接操作）で動かす。
# Chrome が入っている環境（GitHub Actions の ubuntu-latest・手元の Mac）で動く。ChromeDriver は使わない。
require "capybara/rspec"
require "capybara/cuprite"

Capybara.server = :puma, { Silent: true }
Capybara.default_max_wait_time = 5
Capybara.enable_aria_label = true # 「欠席する」「キャンセル」など、aria-label で区別しているボタンを、その名前で探せるようにする

# driven_by :cuprite は、:cuprite のドライバーを Rails が登録し直す。
# そのため Capybara.register_driver で登録した設定は使われない。オプションは driven_by に渡す。
# process_timeout：Chrome の起動を待つ秒数（既定は10秒）。CI では起動が遅く、10秒を超えて失敗することがあるため延ばす。
CUPRITE_OPTIONS = {
  headless: true,
  process_timeout: 30,
  browser_options: ENV["CI"] ? { "no-sandbox" => nil } : {}
}.freeze

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :cuprite, screen_size: [ 1280, 1000 ], options: CUPRITE_OPTIONS.dup
  end

  # system spec で sign_in(user)（ログイン画面を通さないログイン）を使えるようにする
  config.include Devise::Test::IntegrationHelpers, type: :system
end
