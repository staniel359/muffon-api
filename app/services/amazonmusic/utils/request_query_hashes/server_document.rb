module AmazonMusic
  module Utils
    class RequestQueryHashes
      class ServerDocument < AmazonMusic::Base
        REMOVED_DIRECTIVES_NAMES = %w[
          client
          connection
          nonreactive
          unmask
        ].freeze
        TYPENAME_FIELD_DATA = {
          kind: :field,
          alias: nil,
          name: '__typename',
          arguments: [],
          directives: [],
          selection_set: nil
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
          @is_changed = false
          @usages_data = Hash.new do |hash, key|
            hash[key] = new_usage_data
          end

          {
            kind: :document,
            definitions: definitions_without_directives
          }
        end

        def new_usage_data
          {
            variables: Set.new,
            spreads: Set.new,
            is_removed: false
          }
        end

        def definitions_with_typename
          @args[:document_data][:definitions].map do |definition|
            definition_with_typename(
              definition:
                without_unmask(
                  definition:
                )
            )
          end
        end

        def without_unmask(
          definition:
        )
          return definition if definition[:kind] != :fragment

          definition.merge(
            directives:
              definition[:directives].reject do |directive|
                directive[:name] == '_unmask'
              end
          )
        end

        def definition_with_typename(
          definition:
        )
          parent =
            definition[:kind] == :operation ? nil : definition

          definition.merge(
            selection_set:
              selections_with_typename(
                selections: definition[:selection_set],
                parent:
              )
          )
        end

        def selections_with_typename(
          selections:,
          parent:
        )
          return if selections.nil?

          result =
            selections.map do |selection|
              selection_with_typename(
                selection:
              )
            end

          return result unless typename_needed?(selections:, parent:)

          result + [TYPENAME_FIELD_DATA]
        end

        def selection_with_typename(
          selection:
        )
          return selection if selection[:selection_set].nil?

          selection.merge(
            selection_set:
              selections_with_typename(
                selections: selection[:selection_set],
                parent: selection
              )
          )
        end

        def typename_needed?(
          selections:,
          parent:
        )
          return false if parent.nil?

          has_service_field =
            selections.any? do |selection|
              service_field?(
                selection:
              )
            end

          return false if has_service_field

          !exported_field?(field: parent)
        end

        def service_field?(
          selection:
        )
          selection[:kind] == :field &&
            selection[:name].start_with?('__')
        end

        def exported_field?(
          field:
        )
          field[:kind] == :field &&
            field[:directives].any? do |directive|
              directive[:name] == 'export'
            end
        end

        def definitions_without_directives
          definitions = definitions_with_typename
          operations_count = operations_count(definitions:)

          visited_definitions =
            definitions.filter_map do |definition|
              visited_definition(
                definition:,
                operations_count:
              )
            end

          return definitions unless @is_changed

          used_names =
            used_fragments_names(
              definitions: visited_definitions,
              operations_count:
            )

          visited_definitions.filter_map do |definition|
            cleaned_definition(
              definition:,
              used_names:
            )
          end
        end

        def operations_count(
          definitions:
        )
          definitions.count do |definition|
            definition[:kind] == :operation
          end
        end

        def visited_definition(
          definition:,
          operations_count:
        )
          usage_data = usage_data(definition:)
          @is_locally_changed = false

          visited =
            definition.merge(
              directives:
                visit_directives(
                  directives: definition[:directives],
                  usage_data:
                ),
              selection_set:
                visit_selections(
                  selections: definition[:selection_set],
                  usage_data:
                )
            )

          return visited unless removable_fragment?(
            definition: visited,
            operations_count:
          )

          usage_data[:is_removed] = true
          @is_changed = true

          nil
        end

        def removable_fragment?(
          definition:,
          operations_count:
        )
          definition[:kind] == :fragment &&
            @is_locally_changed &&
            operations_count.positive? &&
            definition[:selection_set].all? do |selection|
              selection[:kind] == :field &&
                selection[:name] == '__typename'
            end
        end

        def used_fragments_names(
          definitions:,
          operations_count:
        )
          used_names = []

          definitions.each do |definition|
            add_names(
              names:
                definition_used_names(
                  definition:,
                  operations_count:
                ),
              target: used_names
            )
          end

          index = 0

          while index < used_names.size
            add_names(
              names: fragment_spreads_names(name: used_names[index]),
              target: used_names
            )

            index += 1
          end

          used_names
        end

        def definition_used_names(
          definition:,
          operations_count:
        )
          if definition[:kind] == :operation
            transitive_data(
              usage_data: usage_data(definition:)
            )[:spreads]
          elsif operations_count.zero? &&
                !fragment_removed?(name: definition[:name])
            [definition[:name]]
          else
            []
          end
        end

        def fragment_spreads_names(
          name:
        )
          transitive_data(
            usage_data: fragment_usage_data(name:)
          )[:spreads]
        end

        def fragment_removed?(
          name:
        )
          fragment_usage_data(name:)[:is_removed]
        end

        def add_names(
          names:,
          target:
        )
          names.each do |name|
            target << name unless target.include?(name)
          end
        end

        def cleaned_definition(
          definition:,
          used_names:
        )
          return if removed_fragment_definition?(
            definition:,
            used_names:
          )

          cleaned =
            definition.merge(
              selection_set:
                without_removed_spreads(
                  selections: definition[:selection_set],
                  used_names:
                )
            )

          return cleaned unless operation_with_variables?(
            definition: cleaned
          )

          without_unused_variables(
            operation: cleaned
          )
        end

        def removed_fragment_definition?(
          definition:,
          used_names:
        )
          definition[:kind] == :fragment &&
            removed_fragment?(
              name: definition[:name],
              used_names:
            )
        end

        def operation_with_variables?(
          definition:
        )
          definition[:kind] == :operation &&
            definition[:variables].any?
        end

        def without_unused_variables(
          operation:
        )
          used_variables =
            transitive_data(
              usage_data: usage_data(definition: operation)
            )[:transitive_variables]

          return operation if used_variables.size >= operation[:variables].size

          operation.merge(
            variables:
              operation[:variables].select do |variable|
                used_variables.include?(variable[:name])
              end
          )
        end

        def removed_fragment?(
          name:,
          used_names:
        )
          used_names.exclude?(name) ||
            fragment_removed?(name:)
        end

        def usage_data(
          definition:
        )
          if definition[:kind] == :operation
            @usages_data[[:operation, definition[:name].to_s]]
          else
            fragment_usage_data(
              name: definition[:name]
            )
          end
        end

        def fragment_usage_data(
          name:
        )
          @usages_data[[:fragment, name]]
        end

        def mark_changed
          @is_changed = true
          @is_locally_changed = true
        end

        def transitive_data(
          usage_data:
        )
          return usage_data if usage_data[:transitive_variables]

          usage_data[:transitive_variables] =
            Set.new(usage_data[:variables])

          return usage_data if usage_data[:is_removed]

          usage_data[:spreads].each do |name|
            usage_data[:transitive_variables].merge(
              fragment_transitive_variables(name:)
            )
          end

          usage_data
        end

        def fragment_transitive_variables(
          name:
        )
          transitive_data(
            usage_data: fragment_usage_data(name:)
          )[:transitive_variables]
        end

        def collect_variables(
          value:,
          usage_data:
        )
          case value[:kind]
          when :variable
            usage_data[:variables] << value[:value]
          when :list
            value[:value].each do |item|
              collect_variables(value: item, usage_data:)
            end
          when :object
            value[:value].each do |field|
              collect_variables(value: field[:value], usage_data:)
            end
          end
        end

        def collect_arguments_variables(
          arguments:,
          usage_data:
        )
          arguments&.each do |argument|
            collect_variables(
              value: argument[:value],
              usage_data:
            )
          end
        end

        def visit_directives(
          directives:,
          usage_data:
        )
          directives.filter_map do |directive|
            collect_arguments_variables(
              arguments: directive[:arguments],
              usage_data:
            )

            next directive unless removed_directive?(directive:)

            mark_changed

            nil
          end
        end

        def removed_directive?(
          directive:
        )
          REMOVED_DIRECTIVES_NAMES.include?(
            directive[:name]
          )
        end

        def visit_selections(
          selections:,
          usage_data:
        )
          return if selections.nil?

          selections.filter_map do |selection|
            visited_selection(
              selection:,
              usage_data:
            )
          end
        end

        def visited_selection(
          selection:,
          usage_data:
        )
          if client_selection?(selection:)
            mark_changed

            return
          end

          collect_arguments_variables(
            arguments: selection[:arguments],
            usage_data:
          )

          visited =
            selection.merge(
              directives:
                visit_directives(
                  directives: selection[:directives],
                  usage_data:
                )
            )

          if selection[:kind] == :fragment_spread
            usage_data[:spreads] << selection[:name]
          end

          return visited if selection[:selection_set].nil?

          visited.merge(
            selection_set:
              visit_selections(
                selections: selection[:selection_set],
                usage_data:
              )
          )
        end

        def client_selection?(
          selection:
        )
          selection[:directives].any? do |directive|
            directive[:name] == 'client'
          end
        end

        def without_removed_spreads(
          selections:,
          used_names:
        )
          return if selections.nil?

          selections.filter_map do |selection|
            selection_without_removed_spreads(
              selection:,
              used_names:
            )
          end
        end

        def selection_without_removed_spreads(
          selection:,
          used_names:
        )
          if selection[:kind] == :fragment_spread &&
             removed_fragment?(name: selection[:name], used_names:)
            return
          end

          return selection if selection[:selection_set].nil?

          selection.merge(
            selection_set:
              without_removed_spreads(
                selections: selection[:selection_set],
                used_names:
              )
          )
        end
      end
    end
  end
end
