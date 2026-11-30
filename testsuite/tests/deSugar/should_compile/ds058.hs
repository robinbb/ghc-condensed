-- Test overlapping pattern warnings

module ShouldCompile where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))

f x = case x of
        Just (~1) -> 0
        Just _    -> 1  -- This one cannot match
        Nothing   -> 2
