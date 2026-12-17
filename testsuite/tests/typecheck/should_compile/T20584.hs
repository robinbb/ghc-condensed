{-# LANGUAGE Haskell2010 #-}

module T20584 where

data Decision_Wrap
data Decision_Map

type family DecideFn p where
  DecideFn (_ -> _) = Decision_Map
  DecideFn _ = Decision_Wrap
