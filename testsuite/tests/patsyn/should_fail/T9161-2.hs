{-# LANGUAGE PatternSynonyms #-}

module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

pattern PATTERN = ()

data Proxy (tag :: k) (a :: Type)

wrongLift :: Proxy PATTERN ()
wrongLift = undefined
