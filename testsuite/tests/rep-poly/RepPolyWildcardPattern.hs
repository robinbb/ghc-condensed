module RepPolyWildcardPattern where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foo :: forall rep (a :: TYPE rep). a -> ()
foo _ = ()
