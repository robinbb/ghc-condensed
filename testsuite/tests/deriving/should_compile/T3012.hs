{-# LANGUAGE StandaloneDeriving #-}

module T3012 where

import Prelude

data T a where
    Foo :: T Int
    Bar :: T Bool

deriving instance Show (T a)

