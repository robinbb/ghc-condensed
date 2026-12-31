{-# LANGUAGE PartialTypeSignatures #-}
module Uncurry where

import Prelude

unc :: (_ -> _ -> _) -> (_, _) -> _
unc = uncurry
