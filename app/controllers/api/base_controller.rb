module Api
    class BaseController < ApplicationController
        # CSRF token mechanism issue
        # Stop InvalidAuthenticityToken for curl
        # protect_from_forgery with: :null_session

        #TODO: Add proper authentication for API requests
        skip_forgery_protection
    end
end