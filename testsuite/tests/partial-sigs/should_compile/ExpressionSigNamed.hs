{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module ExpressionSigNamed where

import Data.Bool (Bool(False, True))

bar :: _a -> _a
bar True  = (False :: _a)
bar False = (True :: _a)
