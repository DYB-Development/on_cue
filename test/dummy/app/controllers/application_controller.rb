class ApplicationController < ActionController::Base
  cattr_accessor :signed_in_account

  def current_account
    signed_in_account
  end

  def authenticate_user!
    head :unauthorized unless current_account
  end
end
