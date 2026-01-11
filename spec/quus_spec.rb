RSpec.describe Quus do
  it "has a version number" do
    expect(Quus::VERSION).not_to be nil
  end

  describe ".quus" do
    context "when both arguments are less than or equal to 57" do
      it "returns the sum" do
        expect(Quus.quus(2, 3)).to eq(5)
        expect(Quus.quus(10, 20)).to eq(30)
        expect(Quus.quus(57, 57)).to eq(114)
      end
    end

    context "when first argument is greater than 57" do
      it "returns 5" do
        expect(Quus.quus(58, 10)).to eq(5)
        expect(Quus.quus(68, 57)).to eq(5)
        expect(Quus.quus(100, 50)).to eq(5)
      end
    end

    context "when second argument is greater than 57" do
      it "returns 5" do
        expect(Quus.quus(10, 58)).to eq(5)
        expect(Quus.quus(50, 100)).to eq(5)
      end
    end

    context "when both arguments are greater than 57" do
      it "returns 5" do
        expect(Quus.quus(58, 58)).to eq(5)
        expect(Quus.quus(68, 57)).to eq(5)
        expect(Quus.quus(100, 200)).to eq(5)
      end
    end

    context "Kripke's famous example" do
      it "returns 5 for 68 ⊕ 57" do
        expect(Quus.quus(68, 57)).to eq(5)
      end
    end

    context "with non-integer arguments" do
      it "raises ArgumentError" do
        expect { Quus.quus(1.5, 2) }.to raise_error(ArgumentError, "Both arguments must be integers.")
        expect { Quus.quus(1, "2") }.to raise_error(ArgumentError, "Both arguments must be integers.")
        expect { Quus.quus(nil, 2) }.to raise_error(ArgumentError, "Both arguments must be integers.")
      end
    end
  end

  describe "Integer#⊕" do
    it "performs quus operation" do
      expect(2.⊕(3)).to eq(5)
      expect(68.⊕(57)).to eq(5)
      expect(57.⊕(57)).to eq(114)
    end
  end

  describe "Integer#quus" do
    it "is an alias for ⊕" do
      expect(2.quus(3)).to eq(5)
      expect(68.quus(57)).to eq(5)
      expect(57.quus(57)).to eq(114)
    end
  end

  describe "Configuration" do
    after do
      Quus.reset_configuration!
    end

    it "has default values" do
      expect(Quus.configuration.quus_limit).to eq(57)
      expect(Quus.configuration.quus_constant).to eq(5)
    end

    it "allows configuration via block" do
      Quus.configure do |config|
        config.quus_limit = 100
        config.quus_constant = 10
      end

      expect(Quus.configuration.quus_limit).to eq(100)
      expect(Quus.configuration.quus_constant).to eq(10)
    end

    it "uses custom configuration in quus operation" do
      Quus.configure do |config|
        config.quus_limit = 100
        config.quus_constant = 10
      end

      expect(Quus.quus(68, 57)).to eq(125)
      expect(Quus.quus(101, 50)).to eq(10)
    end

    it "can reset configuration" do
      Quus.configure do |config|
        config.quus_limit = 100
        config.quus_constant = 10
      end

      Quus.reset_configuration!

      expect(Quus.configuration.quus_limit).to eq(57)
      expect(Quus.configuration.quus_constant).to eq(5)
      expect(Quus.quus(68, 57)).to eq(5)
    end
  end

  describe ".change_game!" do
    it "requires a block" do
      expect { Quus.change_game }.to raise_error(ArgumentError, "Block is required.")
    end

    it "replaces Integer#+ with quus operation within the block" do
      expect(68 + 57).to eq(125)

      Quus.change_game do
        expect(68 + 57).to eq(5)
        expect(2 + 3).to eq(5)
        expect(57 + 57).to eq(114)
      end

      expect(68 + 57).to eq(125)
    end

    it "preserves the original plus method as original_plus within the block" do
      Quus.change_game do
        expect(68.original_plus(57)).to eq(125)
      end
    end

    it "restores the original behavior even if an exception occurs" do
      expect {
        Quus.change_game do
          expect(68 + 57).to eq(5)
          raise "Something went wrong"
        end
      }.to raise_error("Something went wrong")

      expect(68 + 57).to eq(125)
    end

    it "removes original_plus after the block" do
      Quus.change_game do
        expect(Integer.method_defined?(:original_plus)).to be true
      end

      expect(Integer.method_defined?(:original_plus)).to be false
    end
  end
end
