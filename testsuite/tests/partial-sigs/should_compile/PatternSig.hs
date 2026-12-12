{-# LANGUAGE PartialTypeSignatures #-}
module PatternSig where

import Data.Bool (Bool(True))

bar :: Bool -> Bool
bar (_ :: _) = True
