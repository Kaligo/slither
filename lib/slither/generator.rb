class Slither
  class Generator
    def initialize(definition, trailing_newline = false)
      @definition = definition
      @generator_should_add_trailing_newline = trailing_newline
      @force_generator_to_add_newline = definition.options[:trailing_newline]
    end

    def generate(data)
      @builder = []
      @definition.sections.each do |section|
        content = data[section.name]
        raise(Slither::RequiredSectionEmptyError, "Required section '#{section.name}' was empty.") if !content&.any? && !section.optional

        content = [content] if content.is_a?(Hash)
        content&.each do |row|
          @builder << section.format(row)
        end
      end
      generate_file_output
    end

    def stream(data, io)
      first_line = true
      @definition.sections.each do |section|
        content = data[section.name]
        raise(Slither::RequiredSectionEmptyError, "Required section '#{section.name}' was empty.") if !content&.any? && !section.optional

        content = [content] if content.is_a?(Hash)
        content&.each do |row|
          io << format_row_for_streaming(row, section, first_line)
          first_line = false
        end
      end
    end

    private

    def generate_file_output
      output = @builder.join(newline)
      output.concat(newline) if add_trailing_newline?
      output
    end

    def add_trailing_newline?
      return true if @force_generator_to_add_newline
      @generator_should_add_trailing_newline
    end

    def newline_needed(first_line)
      first_line ? "".freeze : newline
    end

    def format_row_for_streaming(row, section, first_line)
      if add_trailing_newline?
        section.format(row) + newline
      else
        add_newline = newline_needed(first_line)
        section.format(row).prepend(add_newline)
      end
    end

    def newline
      @newline ||= @definition.options[:new_line] || "\n".freeze
    end
  end
end
