require File.join(File.dirname(__FILE__), 'spec_helper')

describe Slither::Definition do
  let(:definition) { described_class.new(**options) }
  let(:options) { {} }
  let(:section) { mock('section').as_null_object }

  describe 'when alignment' do
    context 'is specified' do
      let(:options) { { align: :right } }
      it 'should have an alignment option' do
        expect(definition.options[:align]).to eq(:right)
      end
    end

    context 'without any specified alignment' do
      it 'should default to being right aligned' do
        expect(definition.options[:align]).to eq(:right)
      end
    end

    context 'when :align is passed to the section' do
      it 'should override the default' do
        expect(definition.options[:align]).to eq(:right)
        definition.section('name', align: :left) {}
        section = definition.sections.find { |sec| sec.name == 'name' }
        expect(section.options[:align]).to eq(:left)
      end
    end
  end

  describe 'when creating a section' do
    it 'should create and yield a new section object' do
      yielded = nil
      definition.section :header do |section|
        yielded = section
      end
      expect(yielded).to be_a(Slither::Section)
      expect(definition.sections.first).to eq(yielded)
    end

    it 'should magically build a section from an unknown method' do
      Slither::Section.should_receive(:new).with(:header, anything).and_return(section)
      definition.header {}
    end

    it 'should not create duplicate section names' do
      expect { definition.section(:header) {} }.not_to raise_error(ArgumentError)
      expect do
        definition.section(:header) do
        end
      end.to raise_error(ArgumentError, "Reserved or duplicate section name: 'header'")
    end

    it 'should throw an error if a reserved section name is used' do
      expect do
        definition.section(:spacer) do
        end
      end.to raise_error(ArgumentError, "Reserved or duplicate section name: 'spacer'")
    end
  end

  describe 'when creating a template' do
    it 'should create a new section' do
      Slither::Section.should_receive(:new).with(:row, anything).and_return(section)
      definition.template(:row) {}
    end

    it 'should yield the new section' do
      Slither::Section.should_receive(:new).with(:row, anything).and_return(section)
      yielded = nil
      definition.template :row do |section|
        yielded = section
      end
      expect(yielded).to eq(section)
    end

    it 'add a section to the templates collection' do
      expect(definition).to have(0).templates
      definition.template :row do |t|
        t.column :id, 3
      end
      expect(definition).to have(1).templates
    end
  end
end
