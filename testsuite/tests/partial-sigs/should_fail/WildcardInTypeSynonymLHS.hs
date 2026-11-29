{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInTypeSynonymLHS where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Foo (a :: _) = Int
