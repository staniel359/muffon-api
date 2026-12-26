module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Tokens < AmazonMusic::Base
        PUNCTUATORS = %w[! $ & ( ) : = @ [ ] { | }].freeze
        IGNORED_CHARACTER_REGEXP = /[\s,\uFEFF]/
        NAME_START_REGEXP = /[_A-Za-z]/
        NAME_CHARACTER_REGEXP = /\w/
        NUMBER_START_REGEXP = /[-0-9]/
        NUMBER_REGEXP = /\A-?(0|[1-9]\d*)(\.\d+)?([eE][+-]?\d+)?/
        BLOCK_QUOTE = '"""'.freeze
        ESCAPED_BLOCK_QUOTE = '\\"""'.freeze
        STRING_ESCAPES_DATA = {
          'n' => "\n",
          't' => "\t",
          'r' => "\r",
          'b' => "\b",
          'f' => "\f"
        }.freeze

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
          tokens = []
          index = 0

          while index < text.length
            token, index = read_token(index:)

            tokens << token if token
          end

          tokens << token_data(kind: :eof)
        end

        def read_token(
          index:
        )
          character = text[index]

          if character.match?(IGNORED_CHARACTER_REGEXP)
            [nil, index + 1]
          elsif character == '#'
            [nil, comment_end_index(index:)]
          elsif text[index, 3] == '...'
            [token_data(kind: :punct, value: '...'), index + 3]
          elsif PUNCTUATORS.include?(character)
            [token_data(kind: :punct, value: character), index + 1]
          else
            read_value_token(index:)
          end
        end

        def read_value_token(
          index:
        )
          character = text[index]

          if character.match?(NAME_START_REGEXP)
            read_name(index:)
          elsif character.match?(NUMBER_START_REGEXP)
            read_number(index:)
          elsif text[index, 3] == BLOCK_QUOTE
            read_block_string(index:)
          elsif character == '"'
            read_string(index:)
          else
            raise(
              bad_request_error,
              "GraphQL: unexpected #{character.inspect} at #{index}"
            )
          end
        end

        def token_data(
          kind:,
          value: nil,
          is_block: false
        )
          {
            kind:,
            value:,
            is_block:
          }
        end

        def comment_end_index(
          index:
        )
          end_index = index + 1

          end_index += 1 while end_index < text.length &&
                               "\n\r".exclude?(text[end_index])

          end_index
        end

        def read_name(
          index:
        )
          end_index = index

          end_index += 1 while end_index < text.length &&
                               text[end_index].match?(NAME_CHARACTER_REGEXP)

          [
            token_data(kind: :name, value: text[index...end_index]),
            end_index
          ]
        end

        def read_number(
          index:
        )
          number_match = text[index..].match(NUMBER_REGEXP)

          unless number_match
            raise(
              bad_request_error,
              "GraphQL: number at #{index}"
            )
          end

          kind = number_match[2] || number_match[3] ? :float : :int

          [
            token_data(kind:, value: number_match[0]),
            index + number_match[0].length
          ]
        end

        def read_block_string(
          index:
        )
          end_index = index + 3
          buffer = +''

          until text[end_index, 3] == BLOCK_QUOTE
            check_unterminated(
              index: end_index,
              kind: 'block string'
            )

            part, end_index = read_block_string_part(index: end_index)

            buffer << part
          end

          [
            token_data(
              kind: :string,
              value: dedented_block_string(raw: buffer),
              is_block: true
            ),
            end_index + 3
          ]
        end

        def read_block_string_part(
          index:
        )
          if text[index, 4] == ESCAPED_BLOCK_QUOTE
            [BLOCK_QUOTE, index + 4]
          else
            [text[index], index + 1]
          end
        end

        def check_unterminated(
          index:,
          kind:
        )
          return if index < text.length

          raise(
            bad_request_error,
            "GraphQL: unterminated #{kind}"
          )
        end

        def read_string(
          index:
        )
          end_index = index + 1
          buffer = +''

          until text[end_index] == '"'
            check_unterminated(
              index: end_index,
              kind: 'string'
            )

            part, end_index = read_string_part(index: end_index)

            buffer << part
          end

          [
            token_data(kind: :string, value: buffer),
            end_index + 1
          ]
        end

        def read_string_part(
          index:
        )
          return read_escape(index:) if text[index] == '\\'

          [text[index], index + 1]
        end

        def read_escape(
          index:
        )
          escape = text[index + 1]

          if escape == 'u'
            [[text[index + 2, 4].hex].pack('U'), index + 6]
          else
            [STRING_ESCAPES_DATA.fetch(escape, escape), index + 2]
          end
        end

        def dedented_block_string(
          raw:
        )
          lines = raw.split(/\r\n|\n|\r/, -1)

          unindented =
            [lines[0]] +
            unindented_lines(
              lines: lines.drop(1),
              indent_size: common_indent_size(lines:)
            )

          without_blank_edges(lines: unindented).join("\n")
        end

        def unindented_lines(
          lines:,
          indent_size:
        )
          return lines if indent_size.nil?

          lines.map do |line|
            line[indent_size..] || ''
          end
        end

        def without_blank_edges(
          lines:
        )
          lines
            .drop_while { |line| blank_line?(line:) }
            .reverse
            .drop_while { |line| blank_line?(line:) }
            .reverse
        end

        def blank_line?(
          line:
        )
          line.to_s.strip.empty?
        end

        def common_indent_size(
          lines:
        )
          lines
            .drop(1)
            .reject { |line| line.strip.empty? }
            .map { |line| line[/\A[ \t]*/].length }
            .min
        end

        def text
          @args[:text]
        end
      end
    end
  end
end
