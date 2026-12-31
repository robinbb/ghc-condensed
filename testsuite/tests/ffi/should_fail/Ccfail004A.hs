
module Ccfail004A (NInt, NIO) where

import Prelude

newtype NInt = NInt Int

newtype NIO a = NIO (IO a)

-- the constructors stay unexported (the test is about abstract newtypes);
-- these instances use them, since an unused name is an error here.
instance Eq NInt where
  NInt a == NInt b = a == b
instance Eq (NIO a) where
  NIO _ == NIO _ = True

