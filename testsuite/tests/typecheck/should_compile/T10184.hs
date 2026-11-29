module T10184 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce

newtype Bar a = Bar (Either a (Bar a))
newtype Age = MkAge Int

x :: Bar Age
x = coerce (Bar (Left (5 :: Int)))
