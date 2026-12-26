module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Document < AmazonMusic::Base
        def call
          check_args

          check_if_not_found

          data
        end

        private

        def required_args
          %i[
            operation_name
            definitions_data
            scripts_data
          ]
        end

        def not_found?
          operation_definition_data.blank?
        end

        def data
          @fragments_data = {}

          visit_fragments(
            names:
              ordered_names(
                definition_data: operation_definition_data,
                selections: operation_data[:selection_set]
              )
          )

          add_missing_fragments

          {
            kind: :document,
            definitions: [operation_data, *@fragments_data.values]
          }
        end

        def operation_definition_data
          @operation_definition_data ||=
            first_definition_data(
              key: "query:#{operation_name}"
            ) ||
            first_definition_data(
              key: "mutation:#{operation_name}"
            )
        end

        def operation_data
          @operation_data ||=
            parsed_definitions(
              text: operation_definition_data[:text]
            ).find do |definition|
              definition[:kind] == :operation &&
                definition[:name] == operation_name
            end
        end

        def visit_fragments(
          names:
        )
          names.each do |name|
            next if @fragments_data.key?(name)

            add_fragment(
              name:
            )
          end
        end

        def add_fragment(
          name:
        )
          definition_data =
            first_definition_data(
              key: "fragment:#{name}"
            ) || raise(not_found_error)

          fragment_data =
            parsed_definitions(
              text: definition_data[:text]
            ).find do |definition|
              definition[:kind] == :fragment &&
                definition[:name] == name
            end

          @fragments_data[name] = fragment_data

          visit_fragments(
            names:
              ordered_names(
                definition_data:,
                selections: fragment_data[:selection_set]
              )
          )
        end

        def add_missing_fragments
          loop do
            missing_names = used_spreads_names - @fragments_data.keys

            break if missing_names.empty?

            visit_fragments(
              names: missing_names
            )
          end
        end

        def used_spreads_names
          [operation_data, *@fragments_data.values].flat_map do |definition|
            spreads_names(
              selections: definition[:selection_set]
            )
          end.uniq
        end

        def spreads_names(
          selections:
        )
          (selections || []).flat_map do |selection|
            own_names =
              selection[:kind] == :fragment_spread ? [selection[:name]] : []

            own_names + spreads_names(
              selections: selection[:selection_set]
            )
          end.uniq
        end

        def ordered_names(
          definition_data:,
          selections:
        )
          spread_names = spreads_names(selections:)
          array_names = array_names(definition_data:)

          return spread_names if array_names.nil?

          remaining_names = spread_names.dup

          slots =
            array_names.map do |array_name|
              slot_name(
                array_name:,
                remaining_names:
              )
            end

          slots.map { |slot| slot || remaining_names.shift }.compact
        end

        def array_names(
          definition_data:
        )
          AmazonMusic::Utils::RequestQueryHashes::FragmentsNames.call(
            script_text: @args[:scripts_data][definition_data[:link]],
            closing_index: definition_data[:closing_index]
          )
        end

        def slot_name(
          array_name:,
          remaining_names:
        )
          return if array_name.nil?

          if remaining_names.include?(array_name)
            return remaining_names.delete(array_name)
          end

          return array_name if fragment_defined?(name: array_name)

          closest_name =
            closest_name(
              name: array_name,
              names: remaining_names
            )

          remaining_names.delete(closest_name) if closest_name
        end

        def fragment_defined?(
          name:
        )
          @args[:definitions_data].key?(
            "fragment:#{name}"
          )
        end

        def closest_name(
          name:,
          names:
        )
          closest_name =
            names.min_by do |candidate_name|
              distance(
                first_text: name.downcase,
                second_text: candidate_name.downcase
              )
            end

          return if closest_name.nil?

          closest_distance =
            distance(
              first_text: name.downcase,
              second_text: closest_name.downcase
            )

          closest_name if closest_distance <= [name.size / 5, 3].max
        end

        def distance(
          first_text:,
          second_text:
        )
          previous_row = (0..second_text.size).to_a

          first_text.each_char.with_index(1) do |first_character, row_index|
            previous_row =
              next_distance_row(
                previous_row:,
                first_character:,
                row_index:,
                second_text:
              )
          end

          previous_row.last
        end

        def next_distance_row(
          previous_row:,
          first_character:,
          row_index:,
          second_text:
        )
          current_row = [row_index]

          second_text.each_char.with_index(1) do |second_character, column|
            substitution_cost =
              first_character == second_character ? 0 : 1

            current_row << [
              previous_row[column] + 1,
              current_row[column - 1] + 1,
              previous_row[column - 1] + substitution_cost
            ].min
          end

          current_row
        end

        def first_definition_data(
          key:
        )
          @args[:definitions_data][key]&.first
        end

        def parsed_definitions(
          text:
        )
          AmazonMusic::Utils::RequestQueryHashes::Parser.call(
            text:
          )[:definitions]
        end

        def operation_name
          @args[:operation_name]
        end
      end
    end
  end
end
