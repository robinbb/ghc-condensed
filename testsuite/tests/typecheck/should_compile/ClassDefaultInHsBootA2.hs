module ClassDefaultInHsBootA2 where

import Prelude

import ClassDefaultInHsBootA1

data I = I Int

instance C I where
  type T I = ()
  def = ()
