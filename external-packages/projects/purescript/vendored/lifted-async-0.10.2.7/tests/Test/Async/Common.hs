module Test.Async.Common
  ( value
  , TestException(..)
  , module X
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand


import Control.Exception.Lifted
import Test.Tasty as X
import Test.Tasty.HUnit as X
import Test.Tasty.TH as X

value :: Int
value = 42

data TestException = TestException
  deriving (Eq, Show)

instance Exception TestException
