{-# LANGUAGE UndecidableInstances, TypeFamilies #-}

module T21302 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Data.Int (Int)

data BoxAssocDouble = BoxAssocDouble (BoxAssoc Int)
  deriving (Eq)

type family Assoc a

data BoxAssoc a = BoxAssoc (Assoc a)

deriving instance c Eq a => Eq (BoxAssoc a)

{-
[W] Eq (BoxAssoc Int)
==>
[W] c0 Eq Int
-}
