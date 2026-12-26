module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Parser < AmazonMusic::Base
        OPERATIONS_TYPES = %w[
          query
          mutation
          subscription
        ].freeze

        def call
          check_args

          data
        end

        private

        def required_args
          %i[
            text
          ]
        end

        def data
          @tokens =
            AmazonMusic::Utils::RequestQueryHashes::Tokens.call(
              text: @args[:text]
            )
          @position = 0

          parse_document
        end

        def current_token
          @tokens[@position]
        end

        def advance
          current_token.tap { @position += 1 }
        end

        def token?(
          kind:,
          value: nil
        )
          current_token[:kind] == kind &&
            (value.nil? || current_token[:value] == value)
        end

        def punctuator?(
          value:
        )
          token?(
            kind: :punct,
            value:
          )
        end

        def expect(
          kind:,
          value: nil
        )
          unless token?(kind:, value:)
            raise(
              bad_request_error,
              "GraphQL: expected #{value || kind}, " \
              "got #{current_token[:value].inspect}"
            )
          end

          advance
        end

        def expect_punctuator(
          value:
        )
          expect(
            kind: :punct,
            value:
          )
        end

        def parse_name
          expect(kind: :name)[:value]
        end

        def parse_document
          definitions = []

          definitions << parse_definition until token?(kind: :eof)

          {
            kind: :document,
            definitions:
          }
        end

        def parse_definition
          return parse_anonymous_operation if punctuator?(value: '{')

          if OPERATIONS_TYPES.include?(current_token[:value])
            parse_operation
          elsif current_token[:value] == 'fragment'
            parse_fragment
          else
            raise(
              bad_request_error,
              "GraphQL: unexpected #{current_token[:value].inspect}"
            )
          end
        end

        def parse_anonymous_operation
          {
            kind: :operation,
            operation: 'query',
            name: nil,
            variables: [],
            directives: [],
            selection_set: parse_selection_set
          }
        end

        def parse_operation
          operation = advance[:value]
          name = token?(kind: :name) ? parse_name : nil
          variables =
            punctuator?(value: '(') ? parse_variables_definitions : []

          {
            kind: :operation,
            operation:,
            name:,
            variables:,
            directives: parse_directives,
            selection_set: parse_selection_set
          }
        end

        def parse_fragment
          advance

          name = parse_name

          expect(kind: :name, value: 'on')

          {
            kind: :fragment,
            name:,
            type_condition: parse_name,
            directives: parse_directives,
            selection_set: parse_selection_set
          }
        end

        def parse_variables_definitions
          expect_punctuator(value: '(')

          variables = []

          variables << parse_variable_definition until punctuator?(value: ')')

          advance

          variables
        end

        def parse_variable_definition
          expect_punctuator(value: '$')

          name = parse_name

          expect_punctuator(value: ':')

          type = parse_type
          default = punctuator?(value: '=') ? (advance && parse_value) : nil

          {
            name:,
            type:,
            default:,
            directives: parse_directives
          }
        end

        def parse_type
          type =
            if punctuator?(value: '[')
              parse_list_type
            else
              parse_name
            end

          punctuator?(value: '!') ? (advance && "#{type}!") : type
        end

        def parse_list_type
          advance

          inner_type = parse_type

          expect_punctuator(value: ']')

          "[#{inner_type}]"
        end

        def parse_selection_set
          expect_punctuator(value: '{')

          selections = []

          selections << parse_selection until punctuator?(value: '}')

          advance

          selections
        end

        def parse_selection
          if punctuator?(value: '...')
            advance

            parse_fragment_selection
          else
            parse_field
          end
        end

        def parse_fragment_selection
          if token?(kind: :name, value: 'on')
            advance

            parse_inline_fragment(
              type_condition: parse_name
            )
          elsif token?(kind: :name)
            {
              kind: :fragment_spread,
              name: parse_name,
              directives: parse_directives
            }
          else
            parse_inline_fragment(
              type_condition: nil
            )
          end
        end

        def parse_inline_fragment(
          type_condition:
        )
          {
            kind: :inline_fragment,
            type_condition:,
            directives: parse_directives,
            selection_set: parse_selection_set
          }
        end

        def parse_field
          name = parse_name
          field_alias = nil

          if punctuator?(value: ':')
            advance

            field_alias = name
            name = parse_name
          end

          {
            kind: :field,
            alias: field_alias,
            name:,
            arguments: punctuator?(value: '(') ? parse_arguments : [],
            directives: parse_directives,
            selection_set:
              punctuator?(value: '{') ? parse_selection_set : nil
          }
        end

        def parse_arguments
          expect_punctuator(value: '(')

          arguments = []

          arguments << parse_argument until punctuator?(value: ')')

          advance

          arguments
        end

        def parse_argument
          name = parse_name

          expect_punctuator(value: ':')

          {
            name:,
            value: parse_value
          }
        end

        def parse_directives
          directives = []

          while punctuator?(value: '@')
            advance

            directives << {
              name: parse_name,
              arguments: punctuator?(value: '(') ? parse_arguments : []
            }
          end

          directives
        end

        def parse_value
          case current_token[:kind]
          when :punct
            parse_punctuator_value
          when :int, :float, :name
            { kind: :raw, value: advance[:value] }
          when :string
            token = advance

            { kind: :string, value: token[:value], is_block: token[:is_block] }
          else
            raise(bad_request_error, 'GraphQL: unexpected value')
          end
        end

        def parse_punctuator_value
          case current_token[:value]
          when '$'
            advance

            { kind: :variable, value: parse_name }
          when '['
            parse_list_value
          when '{'
            parse_object_value
          else
            raise(bad_request_error, 'GraphQL: unexpected value')
          end
        end

        def parse_list_value
          advance

          values = []

          values << parse_value until punctuator?(value: ']')

          advance

          { kind: :list, value: values }
        end

        def parse_object_value
          advance

          fields = []

          fields << parse_argument until punctuator?(value: '}')

          advance

          { kind: :object, value: fields }
        end
      end
    end
  end
end
