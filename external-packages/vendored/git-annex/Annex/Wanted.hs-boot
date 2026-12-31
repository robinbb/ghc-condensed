module Annex.Wanted where

import Prelude

import Annex.Common

wantGet :: LiveUpdate -> Bool -> Maybe Key -> AssociatedFile -> Annex Bool
