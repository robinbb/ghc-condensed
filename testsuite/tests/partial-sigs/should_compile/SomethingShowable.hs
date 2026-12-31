{-# LANGUAGE PartialTypeSignatures, NamedWildCards, GHC2021 #-}
module SomethingShowable where

import Prelude

somethingShowable :: Show _x => _x -> _
somethingShowable x = show (not x)
-- Inferred type: Bool -> String
