{-# LANGUAGE PartialTypeSignatures #-}
module PatternSig where

import Prelude

bar :: Bool -> Bool
bar (_ :: _) = True
