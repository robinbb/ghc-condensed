{-# LANGUAGE MagicHash, UnboxedTuples #-}

import Data.Bounded (Bounded(maxBound))
import System.IO (print)
import GHC.Exts
import GHC.Word

big :: Word
big = maxBound

carry :: Word
carry = case big of
  W# w -> case plusWord2# w w of
    (# hi, lo #) -> W# hi

main = print carry
