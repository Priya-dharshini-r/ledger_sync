class ApplicationController < ActionController::API
    before_action :authenticate_request

    attr_reader :current_user
    
    rescue_from ActiveRecord::StaleObjectError do
        render json: {
        error: 'Conflict detected',
        message: 'This record was modified by another user. Please refresh and try again.'
        }, status: :conflict
    end
    
    private
    
    def authenticate_request
        header = request.headers['Authorization']
        token = header&.split(' ')&.last
        decoded = JsonWebToken.decode(token)
        @current_user = User.find(decoded[:user_id]) if decoded
    rescue
        render json: { error: 'Unauthorized' }, status: :unauthorized
    end
end
