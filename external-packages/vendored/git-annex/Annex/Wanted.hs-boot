module Annex.Wanted where

import Data.Bool (Bool)

import Annex.Common

wantGet :: LiveUpdate -> Bool -> Maybe Key -> AssociatedFile -> Annex Bool
