module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Printer < AmazonMusic::Base
        MAXIMUM_LINE_LENGTH = 80
        STRING_ESCAPE_REGEXP = /[\x00-\x1f"\\\u007f-\u009f]/
        STRING_ESCAPES_DATA = {
          "\b" => '\\b',
          "\t" => '\\t',
          "\n" => '\\n',
          "\f" => '\\f',
          "\r" => '\\r',
          '"' => '\\"',
          '\\' => '\\\\'
        }.freeze

        def call
          check_args

          data
        end

        private

        def required_args
          %i[
            document_data
          ]
        end

        def data
          join_parts(
            parts:
              @args[:document_data][:definitions].map do |definition|
                print_definition(definition:)
              end,
            separator: "\n\n"
          )
        end

        def join_parts(
          parts:,
          separator: ''
        )
          parts
            .compact
            .reject(&:empty?)
            .join(separator)
        end

        def wrap(
          prefix:,
          content:,
          suffix: ''
        )
          return '' if content.blank?

          "#{prefix}#{content}#{suffix}"
        end

        def indent(
          text:
        )
          wrap(
            prefix: '  ',
            content: text.gsub("\n", "\n  ")
          )
        end

        def block(
          lines:
        )
          wrap(
            prefix: "{\n",
            content: indent(text: join_parts(parts: lines, separator: "\n")),
            suffix: "\n}"
          )
        end

        def print_definition(
          definition:
        )
          if definition[:kind] == :operation
            print_operation(operation: definition)
          else
            print_fragment(fragment: definition)
          end
        end

        def print_operation(
          operation:
        )
          prefix =
            join_parts(
              parts: [
                operation[:operation],
                join_parts(
                  parts: [
                    operation[:name],
                    print_variables_definitions(
                      variables: operation[:variables]
                    )
                  ]
                ),
                print_directives(directives: operation[:directives])
              ],
              separator: ' '
            )

          selection_set =
            print_selection_set(
              selections: operation[:selection_set]
            )

          prefix == 'query' ? selection_set : "#{prefix} #{selection_set}"
        end

        def print_variables_definitions(
          variables:
        )
          wrap(
            prefix: '(',
            content:
              join_parts(
                parts:
                  variables.map do |variable|
                    print_variable_definition(variable:)
                  end,
                separator: ', '
              ),
            suffix: ')'
          )
        end

        def print_fragment(
          fragment:
        )
          directives =
            wrap(
              prefix: '',
              content: print_directives(directives: fragment[:directives]),
              suffix: ' '
            )

          "fragment #{fragment[:name]} on #{fragment[:type_condition]} " \
            "#{directives}" \
            "#{print_selection_set(selections: fragment[:selection_set])}"
        end

        def print_variable_definition(
          variable:
        )
          default =
            wrap(
              prefix: ' = ',
              content:
                variable[:default] &&
                  print_value(value: variable[:default])
            )

          directives =
            wrap(
              prefix: ' ',
              content: print_directives(directives: variable[:directives])
            )

          "$#{variable[:name]}: #{variable[:type]}#{default}#{directives}"
        end

        def print_selection_set(
          selections:
        )
          return '' if selections.nil?

          block(
            lines:
              selections.map do |selection|
                print_selection(selection:)
              end
          )
        end

        def print_selection(
          selection:
        )
          case selection[:kind]
          when :field
            print_field(field: selection)
          when :fragment_spread
            print_fragment_spread(spread: selection)
          when :inline_fragment
            print_inline_fragment(fragment: selection)
          end
        end

        def print_fragment_spread(
          spread:
        )
          directives =
            wrap(
              prefix: ' ',
              content: print_directives(directives: spread[:directives])
            )

          "...#{spread[:name]}#{directives}"
        end

        def print_field(
          field:
        )
          join_parts(
            parts: [
              print_field_arguments(field:),
              print_directives(directives: field[:directives]),
              print_selection_set(selections: field[:selection_set])
            ],
            separator: ' '
          )
        end

        def print_field_arguments(
          field:
        )
          prefix =
            wrap(prefix: '', content: field[:alias], suffix: ': ') +
            field[:name]

          arguments =
            field[:arguments].map do |argument|
              print_argument(argument:)
            end

          line =
            prefix +
            wrap(
              prefix: '(',
              content: join_parts(parts: arguments, separator: ', '),
              suffix: ')'
            )

          return line if line.length <= MAXIMUM_LINE_LENGTH

          prefix +
            wrap(
              prefix: "(\n",
              content:
                indent(
                  text: join_parts(parts: arguments, separator: "\n")
                ),
              suffix: "\n)"
            )
        end

        def print_inline_fragment(
          fragment:
        )
          join_parts(
            parts: [
              '...',
              wrap(prefix: 'on ', content: fragment[:type_condition]),
              print_directives(directives: fragment[:directives]),
              print_selection_set(selections: fragment[:selection_set])
            ],
            separator: ' '
          )
        end

        def print_argument(
          argument:
        )
          "#{argument[:name]}: #{print_value(value: argument[:value])}"
        end

        def print_directives(
          directives:
        )
          join_parts(
            parts:
              directives.map do |directive|
                print_directive(directive:)
              end,
            separator: ' '
          )
        end

        def print_directive(
          directive:
        )
          arguments =
            directive[:arguments].map do |argument|
              print_argument(argument:)
            end

          "@#{directive[:name]}" +
            wrap(
              prefix: '(',
              content: join_parts(parts: arguments, separator: ', '),
              suffix: ')'
            )
        end

        def print_value(
          value:
        )
          case value[:kind]
          when :variable
            "$#{value[:value]}"
          when :raw
            value[:value]
          when :list
            print_list_value(values: value[:value])
          when :object
            print_object_value(fields: value[:value])
          when :string
            print_string_value(value:)
          end
        end

        def print_list_value(
          values:
        )
          items =
            values.map do |item|
              print_value(value: item)
            end

          "[#{join_parts(parts: items, separator: ', ')}]"
        end

        def print_object_value(
          fields:
        )
          items =
            fields.map do |field|
              print_argument(argument: field)
            end

          "{#{join_parts(parts: items, separator: ', ')}}"
        end

        def print_string_value(
          value:
        )
          if value[:is_block]
            print_block_string(text: value[:value])
          else
            print_string(text: value[:value])
          end
        end

        def print_string(
          text:
        )
          escaped_text =
            text.gsub(STRING_ESCAPE_REGEXP) do |character|
              STRING_ESCAPES_DATA[character] ||
                format('\\u%04X', character.ord)
            end

          "\"#{escaped_text}\""
        end

        def print_block_string(
          text:
        )
          escaped_text = text.gsub('"""', '\\"""')

          if single_line_block?(text:)
            "\"\"\"#{escaped_text}\"\"\""
          else
            "\"\"\"\n#{escaped_text}\n\"\"\""
          end
        end

        def single_line_block?(
          text:
        )
          text.exclude?("\n") &&
            !text.start_with?(' ', "\t") &&
            !text.end_with?('"', '\\')
        end
      end
    end
  end
end
