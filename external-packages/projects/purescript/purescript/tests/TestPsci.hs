module TestPsci where



import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)

import TestPsci.CommandTest (commandTests)
import TestPsci.CompletionTest (completionTests)
import TestPsci.EvalTest (evalTests)

import Test.Hspec (Spec)

spec :: Spec
spec = do
  completionTests
  commandTests
  evalTests
