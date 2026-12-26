module AmazonMusic
  module Utils
    class RequestQueryHashes < AmazonMusic::Base
      def call
        data
      end

      private

      def data
        operations_names.index_with do |operation_name|
          operation_hash(
            operation_name:
          )
        end
      end

      def operations_names
        REQUEST_QUERIES_NAMES_DATA.values
      end

      def operation_hash(
        operation_name:
      )
        Digest::SHA256.hexdigest(
          operation_text(
            operation_name:
          )
        )
      rescue Muffon::Error::NotFoundError
        nil
      end

      def operation_text(
        operation_name:
      )
        AmazonMusic::Utils::RequestQueryHashes::Printer.call(
          document_data:
            server_document_data(
              operation_name:
            )
        )
      end

      def server_document_data(
        operation_name:
      )
        AmazonMusic::Utils::RequestQueryHashes::ServerDocument.call(
          document_data:
            document_data(
              operation_name:
            )
        )
      end

      def document_data(
        operation_name:
      )
        AmazonMusic::Utils::RequestQueryHashes::Document.call(
          operation_name:,
          definitions_data:,
          scripts_data:
        )
      end

      def definitions_data
        @definitions_data ||=
          AmazonMusic::Utils::RequestQueryHashes::Definitions.call(
            scripts_data:
          )
      end

      def scripts_data
        @scripts_data ||=
          AmazonMusic::Utils::RequestQueryHashes::Scripts.call(
            page_url: @args[:page_url]
          )
      end
    end
  end
end
