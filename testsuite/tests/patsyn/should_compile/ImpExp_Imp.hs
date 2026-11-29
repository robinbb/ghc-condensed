module ShouldFail where

import Data.Maybe (Maybe(Just, Nothing))

import ImpExp_Exp

single :: [a] -> Maybe a
single (Single x) = Just x
single _ = Nothing
