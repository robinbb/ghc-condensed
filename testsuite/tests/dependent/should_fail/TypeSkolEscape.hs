-- NB: -fprint-explicit-runtime-reps enabled in all.T

module TypeSkolEscape where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types
import GHC.Exts

type Bad = forall (v :: RuntimeRep) (a :: TYPE v). a
