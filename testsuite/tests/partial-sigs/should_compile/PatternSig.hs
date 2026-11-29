{-# LANGUAGE PartialTypeSignatures #-}
module PatternSig where

import Data.Bool (Bool(True))

bar :: Bool -> Bool
bar (x :: _) = True
