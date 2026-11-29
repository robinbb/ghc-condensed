module ShouldSucceed where

import Data.Eq (Eq)

class (Eq a) => A a where
 op1 :: a -> a
