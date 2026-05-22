module Vision
  class Base
    def initialize(config)
      @config = config
    end

    # Returns a Vision::Result with count (integer) and reasoning (string).
    # Raises Vision::ProviderError on failure.
    def analyse(image_blob)
      raise NotImplementedError
    end

    private

    def structured_counting_prompt
      <<~PROMPT
        You are counting people in a church congregation photo for attendance tracking.

        Use the following methodology for accuracy:
        1. Mentally divide the image into a grid of sections (e.g. left/centre/right, front/back).
        2. Count every visible person section by section.
        3. Include anyone whose head is at least partially visible.
        4. Exclude people depicted in artwork, paintings, screens, or projected images.
        5. Verify your count using a second pass from a different starting point (e.g. row by row front to back).
        6. If the two counts differ by more than 2, perform a third count and take the median.

        Respond ONLY with valid JSON and nothing else — no markdown, no explanation:
        {"count": <integer>, "reasoning": "<one or two sentences explaining how you arrived at the count>"}
      PROMPT
    end
  end
end

class Vision::ProviderError < StandardError; end
