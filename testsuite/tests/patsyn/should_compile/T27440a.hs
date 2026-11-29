{-# LANGUAGE PatternSynonyms, TypeAbstractions #-}
module T27440a where

import Data.Bool (Bool(False))
import Data.String (String)

import Data.Kind (Type)

newtype Lit = Lit { litName :: String }

type LitOfValue :: Bool -> Type
newtype LitOfValue v = LitOfValue { underlyingLit :: Lit }

pattern FalseLit :: Lit -> LitOfValue False
pattern FalseLit a = LitOfValue @False a
