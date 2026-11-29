module TestModule where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN module "Module annotation" #-}

{-# ANN type TestType "Type annotation" #-}
{-# ANN TestType "Constructor annotation" #-}
data TestType = TestType

{-# ANN testValue "Value annotation" #-}
testValue :: Int
testValue = 42
