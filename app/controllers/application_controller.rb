class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_paper_trail_whodunnit

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :unread_notifications_count

  private

  def unread_notifications_count
    return 0 unless user_signed_in?

    policy_scope(Notification).where(read: false).count
  end

  def after_sign_in_path_for(_resource)
    dashboard_path
  end

  def after_sign_out_path_for(_resource)
    new_user_session_path
  end

  def set_paper_trail_whodunnit
    return unless defined?(PaperTrail)

    PaperTrail.request.whodunnit = if respond_to?(:user_signed_in?) && user_signed_in?
      current_user&.id&.to_s
    end
  end

  def user_not_authorized
    if request.path.start_with?("/api/")
      render json: { error: "У вас недостаточно прав" }, status: :forbidden
      return
    end

    respond_to do |format|
      format.html do
        redirect_to(request.referer.presence || root_path,
                    alert: "У вас недостаточно прав для этого действия")
      end
      format.json { render json: { error: "У вас недостаточно прав" }, status: :forbidden }
    end
  end
end
