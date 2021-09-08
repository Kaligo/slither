require File.join(File.dirname(__FILE__), 'spec_helper')

describe Slither::Generator do
  let(:optional) { false }
  let(:data) do
    {
      header: [{ type: 'HEAD', file_id: '1' }],
      body: [
        { first: 'Paul', last: 'Hewson' },
        { first: 'Dave', last: 'Evans' }
      ],
      footer: [{ type: 'FOOT', file_id: '1' }]
    }
  end
  let(:generator) { described_class.new(definition, force_trailing_newline) }
  let(:force_trailing_newline) { false }

  describe '#generate' do
    context 'when trailing newline is not needed based on the definition' do
      let(:definition) do
        Slither.define :test do |d|
          d.header optional: optional do |h|
            h.trap { |line| line[0, 4] == 'HEAD' }
            h.column :type, 4
            h.column :file_id, 10
          end
          d.body optional: optional do |b|
            b.trap { |line| line[0, 4] =~ /[^(HEAD|FOOT)]/ }
            b.column :first, 10
            b.column :last, 10
          end
          d.footer do |f|
            f.trap { |line| line[0, 4] == 'FOOT' }
            f.column :type, 4
            f.column :file_id, 10
          end
        end
      end

      context 'when body and header are required' do
        context 'when there is no data for a required section' do
          before { data.delete :header }

          it 'should raise an error' do
            expect do
              generator.generate(data)
            end.to raise_error(Slither::RequiredSectionEmptyError, "Required section 'header' was empty.")
          end
        end

        context 'when the data is empty for a required section' do
          before { data[:body] = [] }

          it 'should raise an error' do
            expect do
              generator.generate(data)
            end.to raise_error(Slither::RequiredSectionEmptyError, "Required section 'body' was empty.")
          end
        end
      end

      context 'when body and header are optional' do
        let(:optional) { true }

        context 'when there is no data for a required section' do
          before { data.delete :header }

          it 'should not raise an error' do
            expect { generator.generate(data) }.not_to raise_error
          end
        end

        context 'when the data is empty for a required section' do
          before { data[:body] = [] }

          it 'should not raise an error' do
            expect { generator.generate(data) }.not_to raise_error
          end
        end
      end

      it 'should generate a string without a trailing newline' do
        expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1"
        expect(generator.generate(data)).to eq(expected)
      end

      context 'but needed based on the generator' do
        let(:force_trailing_newline) { true }

        it 'should generate a string with a trailing newline' do
          expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1\n"
          expect(generator.generate(data)).to eq(expected)
        end
      end

      context 'when content is not an array but enumerable' do
        class CustomEnumerable
          include Enumerable

          RECORD = { first: 'Paul', last: 'Hewson' }.freeze

          def each
            3.times do
              yield RECORD
            end
          end
        end

        it 'should generate expected output' do
          data[:body] = CustomEnumerable.new
          expected = "HEAD         1\n      Paul    Hewson\n      Paul    Hewson\n      Paul    Hewson\nFOOT         1"
          expect(generator.generate(data)).to eq(expected)
        end
      end

      context 'when content is hash' do
        before { data[:body] = { first: 'Paul', last: 'Hewson' } }

        it 'should generate expected output' do
          expected = "HEAD         1\n      Paul    Hewson\nFOOT         1"
          expect(generator.generate(data)).to eq(expected)
        end
      end
    end

    context 'when trailing newline is needed based on the definition' do
      let(:definition) do
        Slither.define :test, trailing_newline: true do |d|
          d.header do |h|
            h.trap { |line| line[0, 4] == 'HEAD' }
            h.column :type, 4
            h.column :file_id, 10
          end
          d.body do |b|
            b.trap { |line| line[0, 4] =~ /[^(HEAD|FOOT)]/ }
            b.column :first, 10
            b.column :last, 10
          end
          d.footer do |f|
            f.trap { |line| line[0, 4] == 'FOOT' }
            f.column :type, 4
            f.column :file_id, 10
          end
        end
      end

      it 'should generate a string with a trailing newline' do
        expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1\n"
        expect(generator.generate(data)).to eq(expected)
      end

      context 'and needed based on the generator' do
        let(:force_trailing_newline) { true }

        it 'should generate a string with a trailing newline' do
          expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1\n"
          expect(generator.generate(data)).to eq(expected)
        end
      end
    end
  end

  describe "#stream" do
    let(:trailing_newline) { false }
    let(:definition) do
      Slither.define :test, trailing_newline: trailing_newline do |d|
        d.header do |h|
          h.trap { |line| line[0, 4] == 'HEAD' }
          h.column :type, 4
          h.column :file_id, 10
        end
        d.body do |b|
          b.trap { |line| line[0, 4] =~ /[^(HEAD|FOOT)]/ }
          b.column :first, 10
          b.column :last, 10
        end
        d.footer do |f|
          f.trap { |line| line[0, 4] == 'FOOT' }
          f.column :type, 4
          f.column :file_id, 10
        end
      end
    end

    it 'should generate a string without a trailing newline' do
      io = StringIO.new
      expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1"
      generator.stream(data, io)
      io.rewind
      expect(io.read).to eq(expected)
    end

    context "when trailing newline is needed" do
      let(:trailing_newline) { true }

      it "should generate a string without a trailing newline" do
        io = StringIO.new
        expected = "HEAD         1\n      Paul    Hewson\n      Dave     Evans\nFOOT         1\n"
        generator.stream(data, io).should
        io.rewind
        io.read.should == expected
      end
    end
  end
end
