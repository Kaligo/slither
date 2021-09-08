require File.join(File.dirname(__FILE__), 'spec_helper')

describe Slither::Definition do
  let(:definition) { described_class.new(**options) }
  let(:options) { {} }
  let(:section) { mock('section').as_null_object }

  describe "when alignment" do

    context "is specified" do
      let(:options) { { align: :right } }
      it "should have an alignment option" do
        definition.options[:align].should == :right
      end
    end

    context "without any specified alignment" do
      it "should default to being right aligned" do
        definition.options[:align].should == :right
      end
    end

    context "when :align is passed to the section" do
      it "should override the default" do
        definition.options[:align].should == :right
        definition.section('name', :align => :left) {}
        section = definition.sections.find { |sec| sec.name == 'name' }
        section.options[:align].should eq(:left)
      end
    end
  end

  describe "when creating a section" do
    it "should create and yield a new section object" do
      yielded = nil
      definition.section :header do |section|
        yielded = section
      end
      yielded.should be_a(Slither::Section)
      definition.sections.first.should == yielded
    end

    it "should magically build a section from an unknown method" do
      Slither::Section.should_receive(:new).with(:header, anything()).and_return(section)
      definition.header {}
    end

    it "should not create duplicate section names" do
      lambda { definition.section(:header) {} }.should_not raise_error(ArgumentError)
      lambda { definition.section(:header) {} }.should raise_error(ArgumentError, "Reserved or duplicate section name: 'header'")
    end

    it "should throw an error if a reserved section name is used" do
      lambda { definition.section(:spacer) {} }.should raise_error(ArgumentError, "Reserved or duplicate section name: 'spacer'")
    end
  end

  describe "when creating a template" do
    it "should create a new section" do
      Slither::Section.should_receive(:new).with(:row, anything()).and_return(section)
      definition.template(:row) {}
    end

    it "should yield the new section" do
      Slither::Section.should_receive(:new).with(:row, anything()).and_return(section)
      yielded = nil
      definition.template :row do |section|
        yielded = section
      end
      yielded.should == section
    end

    it "add a section to the templates collection" do
      definition.should have(0).templates
      definition.template :row do |t|
        t.column :id, 3
      end
      definition.should have(1).templates
    end
  end
end
