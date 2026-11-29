{-# LANGUAGE TypeFamilies #-}

module T11623 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family T where { Maybe T = Int }
