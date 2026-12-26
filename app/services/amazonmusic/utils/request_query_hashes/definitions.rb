module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Definitions < AmazonMusic::Base
        DEFINITION_REGEXP =
          /(query|mutation|fragment)(?:\s|\\[nrt])+([_A-Za-z]\w*)/

        def call
          check_args

          data
        end

        private

        def required_args
          %i[
            scripts_data
          ]
        end

        def data
          definitions_data = {}

          @args[:scripts_data].each do |link, script_text|
            add_script_definitions(
              definitions_data:,
              link:,
              script_text:
            )
          end

          definitions_data
        end

        def add_script_definitions(
          definitions_data:,
          link:,
          script_text:
        )
          script_definitions(link:, script_text:).each do |definition_data|
            key = "#{definition_data[:kind]}:#{definition_data[:name]}"
            definitions = (definitions_data[key] ||= [])

            next if duplicate_definition?(definitions:, definition_data:)

            definitions << definition_data
          end
        end

        def duplicate_definition?(
          definitions:,
          definition_data:
        )
          definitions.any? do |item|
            item[:text] == definition_data[:text]
          end
        end

        def script_definitions(
          link:,
          script_text:
        )
          definitions = []
          position = 0

          while (index = script_text.index(DEFINITION_REGEXP, position))
            kind, name = Regexp.last_match.captures
            position = index + 1

            definition =
              definition_data(
                link:,
                script_text:,
                index:,
                kind:,
                name:
              )

            definitions << definition if definition
          end

          definitions
        end

        def definition_data(
          link:,
          script_text:,
          index:,
          kind:,
          name:
        )
          literal_data =
            AmazonMusic::Utils::RequestQueryHashes::StringLiteral.call(
              text: script_text,
              position: index
            )

          return if literal_data.blank?
          return unless literal_data[:value].match?(
            definition_regexp(kind:, name:)
          )

          {
            kind:,
            name:,
            text: literal_data[:value],
            link:,
            closing_index: literal_data[:closing_index]
          }
        end

        def definition_regexp(
          kind:,
          name:
        )
          /\b#{kind}\s+#{Regexp.escape(name)}\b/
        end
      end
    end
  end
end
