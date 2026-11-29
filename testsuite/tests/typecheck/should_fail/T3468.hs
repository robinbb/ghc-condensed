{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE ExistentialQuantification #-}

module T3468 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T3468a

data Tool d = forall a r . F a

