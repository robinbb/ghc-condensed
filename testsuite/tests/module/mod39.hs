{-# LANGUAGE Haskell2010 #-}
-- !!! Class variable constraints on member funs
module M where
import Prelude
class C a where f :: Eq a => a
