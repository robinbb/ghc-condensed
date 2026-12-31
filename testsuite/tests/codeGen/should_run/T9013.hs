{-# LANGUAGE MagicHash, UnboxedTuples #-}

import Prelude
import GHC.Exts

big :: Word
big = maxBound

carry :: Word
carry = case big of
  W# w -> case plusWord2# w w of
    (# hi, _ #) -> W# hi

main = print carry
