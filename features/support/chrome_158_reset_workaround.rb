# Workaround for Chrome 158 rejecting origin "*" in Storage.clearDataForOrigin,
# which Capybara 3.40.0 sends on every session reset.
# See https://github.com/teamcapybara/capybara/issues/2865
# Remove once Capybara ships https://github.com/teamcapybara/capybara/pull/2868
# The code below was cribbed from https://github.com/alphagov/content-data-admin/pull/2283
module ChromeResetWithoutWildcard
private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    return unless params[:storageTypes].include?("local_storage") && Capybara.current_session.server

    super(cmd, { origin: Capybara.current_session.server.base_url, storageTypes: "local_storage" })
  end
end

if Gem::Version.new(Capybara::VERSION) > Gem::Version.new("3.40.0")
  raise "Capybara has been upgraded to #{Capybara::VERSION}. Check whether it includes " \
        "https://github.com/teamcapybara/capybara/pull/2868 and, if so, delete #{__FILE__}"
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcard)
