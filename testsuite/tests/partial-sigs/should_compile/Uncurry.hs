{-# LANGUAGE PartialTypeSignatures #-}
module Uncurry where

import Data.Tuple (uncurry)

unc :: (_ -> _ -> _) -> (_, _) -> _
unc = uncurry
