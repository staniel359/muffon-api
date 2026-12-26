module AmazonMusic
  module Utils
    class RequestQueryHashes
      class FragmentsNames < AmazonMusic::Base
        ARRAY_START_REGEXP = /\A\s*,\s*\[/
        EXPORT_NAME_REGEXP = /(\w+?)Fragment\s*\z/
        PROPERTY_NAME_REGEXP = /\.\s*(\w+)\s*\z/
        VARIABLE_NAME_REGEXP = /\A[$\w]+\z/
        FRAGMENT_NAME_REGEXP = /fragment(?:\s|\\[nrt])+(\w+)/
        LOOKBEHIND_LENGTH = 300_000
        ASSIGNMENT_LENGTH = 600

        def call
          check_args

          return if array_start_match.nil?

          data
        end

        private

        def required_args
          %i[
            script_text
            closing_index
          ]
        end

        def data
          return [] if array_body.strip.empty?

          array_elements.map do |element|
            element_name(
              element:
            )
          end
        end

        def array_start_match
          @array_start_match ||=
            script_text[closing_index + 1, 50]
            &.match(ARRAY_START_REGEXP)
        end

        def array_start_index
          closing_index + 1 + array_start_match[0].length
        end

        def array_body
          @array_body ||=
            script_text[array_start_index...array_end_index]
        end

        def array_end_index
          index = array_start_index
          depth = 1

          while index < script_text.length && depth.positive?
            depth += 1 if script_text[index] == '['
            depth -= 1 if script_text[index] == ']'

            index += 1
          end

          index - 1
        end

        def array_elements
          parts = [+'']
          depth = 0

          array_body.each_char do |character|
            depth += 1 if '([{'.include?(character)
            depth -= 1 if ')]}'.include?(character)

            if character == ',' && depth.zero?
              parts << +''
            else
              parts.last << character
            end
          end

          parts.map(&:strip).reject(&:empty?)
        end

        def element_name(
          element:
        )
          export_match = element.match(EXPORT_NAME_REGEXP)
          return export_match[1] if export_match

          property_match = element.match(PROPERTY_NAME_REGEXP)
          return property_match[1] if property_match

          return unless element.match?(VARIABLE_NAME_REGEXP)

          variable_fragment_name(
            variable_name: element
          )
        end

        def variable_fragment_name(
          variable_name:
        )
          assignment_index =
            lookbehind_text.rindex(
              assignment_regexp(
                variable_name:
              )
            )

          return if assignment_index.nil?

          lookbehind_text[assignment_index, ASSIGNMENT_LENGTH]
            .match(FRAGMENT_NAME_REGEXP)
            &.[](1)
        end

        def lookbehind_text
          @lookbehind_text ||=
            script_text[lookbehind_start_index...array_start_index]
        end

        def lookbehind_start_index
          [
            array_start_index - LOOKBEHIND_LENGTH,
            0
          ].max
        end

        def assignment_regexp(
          variable_name:
        )
          /(?<![\w$.])#{Regexp.escape(variable_name)}\s*=(?!=)/
        end

        def script_text
          @args[:script_text]
        end

        def closing_index
          @args[:closing_index]
        end
      end
    end
  end
end
