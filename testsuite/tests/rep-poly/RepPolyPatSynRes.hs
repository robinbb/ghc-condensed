{-# LANGUAGE Haskell2010 #-}

{-# LANGUAGE GADTs #-}
{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}

module RepPolyPatSynRes where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

pattern Pat :: forall rep (a :: TYPE rep). ( () ~ () ) => a
pattern Pat <- ( undefined -> True )
