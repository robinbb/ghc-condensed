module ShouldSucceed where

import Data.Bool (Bool(False, True))

data X a = Tag a 

class Reps r where
 f :: r -> r -> r

instance Reps (X q) where
-- f (Tag x) (Tag y) = Tag y
 f _ y = y

instance Reps Bool where
 f True True = True
 f _ _ = False

g x = f x x


