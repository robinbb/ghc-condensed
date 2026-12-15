{-# LANGUAGE StandaloneDeriving #-}

module T8950 where

import Data.Bool (Bool(True))
import Data.Eq (Eq)

import Data.Typeable

data Foo = Bar
  deriving (Eq)

data Baz = Quux


rep1 = typeRep (Proxy :: Proxy Bool)
rep2 = typeRep (Proxy :: Proxy 'True)
rep3 = typeRep (Proxy :: Proxy Foo)
rep4 = typeRep (Proxy :: Proxy Bar)
