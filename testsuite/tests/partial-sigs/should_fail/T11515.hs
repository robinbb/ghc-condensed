{-# LANGUAGE ConstraintKinds, TypeFamilies #-}

module T11515 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family ShowSyn a where ShowSyn a = Show a

foo :: (ShowSyn a, _) => a -> String
foo x = show x
