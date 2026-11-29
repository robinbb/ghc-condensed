{-# LANGUAGE StandaloneDeriving, GHC2021 #-}

{-# OPTIONS_GHC -Wmissing-deriving-strategies #-}

module T24955c () where

import Data.Eq (Eq)

data Foo a = Foo a

deriving instance Eq a => Eq (Foo a)
