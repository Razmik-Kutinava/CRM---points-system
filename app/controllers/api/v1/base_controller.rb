# frozen_string_literal: true

module Api
  module V1
    class BaseController < ApplicationController
      protect_from_forgery with: :null_session

      before_action :authenticate_user!

      private

      def permit_record(model_class, root_key)
        attrs = (model_class.column_names - %w[id created_at updated_at]).map(&:to_sym)
        params.require(root_key).permit(*attrs)
      end
    end
  end
end
