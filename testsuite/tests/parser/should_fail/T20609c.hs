{-# LANGUAGE PatternSynonyms #-}

module T20609c where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Declarations in this module used to be accepted by GHC
-- before `forall` became a keyword (#23719).

pattern Pat forall = forall

pattern RPat { forall } = forall

