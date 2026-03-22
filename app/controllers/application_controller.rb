class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_paper_trail_whodunnit

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def set_paper_trail_whodunnit
    return unless defined?(PaperTrail)

    PaperTrail.request.whodunnit = if respond_to?(:user_signed_in?) && user_signed_in?
      current_user&.id&.to_s
    end
  end

  def user_not_authorized
    respond_to do |format|
      format.html { head :forbidden }
      format.json { render json: { error: "forbidden" }, status: :forbidden }
    end
  end
end
