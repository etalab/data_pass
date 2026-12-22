class DashboardEnregistrementsFacade < DashboardHabilitationsFacade
  def authorization_class
    WalletRegistration
  end

  def tab_type
    'enregistrements'
  end
end
