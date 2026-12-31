-- !!! printing Floats; was a bug in hbc (reported by andy)
--

import Prelude
main = print ((fromIntegral (42 :: Int)) :: Float)
