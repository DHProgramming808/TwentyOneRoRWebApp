module Api
    class AuthController < BaseController
        #public/anonymous endpoint

        def register
            name = params.require(:name).to_s.strip
            password = params.require(:password).to_s

            user = User.new(name: name, password: password)

            if user.save
                token = JwtService.encode({ "user_id" => user.id })
                render json: { token: token }, status: :created
            else
                render json: { error: 'Registration failed' }, status: :unprocessable_entity
            end
        end

        def login
            name = params.require(:name).to_s.strip
            password = params.require(:password).to_s

            user = User.find_by(name: name)

            if user&.authenticate(password)
                token = JwtService.encode({ "user_id" => user.id })
                render json: { token: token }, status: :ok
            else
                render json: { error: 'Invalid username or password' }, status: :unauthorized
            end
        end
    end
end