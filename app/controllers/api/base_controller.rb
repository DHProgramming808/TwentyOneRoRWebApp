module Api
    class BaseController < ApplicationController
        # CSRF token mechanism issue
        # Stop InvalidAuthenticityToken for curl
        # protect_from_forgery with: :null_session

        #TODO: Add proper authentication for API requests
        skip_forgery_protection

        private

        def authenticate_user!
            token = bearer_token
            payload = JwtService.decode(token)

            if payload.nil?
                render json: { error: 'Unauthorized' }, status: :unauthorized
                return
            end

            @current_user = User.find_by(id: payload[0]['user_id'])
            if @current_user.nil?
                render json: { error: 'Unauthorized' }, status: :unauthorized
            end
        end

        def current_user
            @current_user
        end

        def bearer_token
            auth_header = request.headers['Authorization']
            return nil if auth_header.blank?

            token = auth_header.split('Bearer ').strip
        end
    end
end