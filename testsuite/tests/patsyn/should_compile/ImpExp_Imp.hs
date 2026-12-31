module ShouldFail where

import Prelude

import ImpExp_Exp

single :: [a] -> Maybe a
single (Single x) = Just x
single _ = Nothing
