{-# LANGUAGE UndecidableInstances #-}

module T21302 where

import Prelude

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
