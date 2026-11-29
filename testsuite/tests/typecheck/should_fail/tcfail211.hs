{-# LANGUAGE ImplicitParams #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class (?imp :: Int) => D t where
    methodD :: t -> t

instance (?imp :: Int) => D Int where
    methodD x = x + ?imp

test :: D Int => Int
test = methodD ?imp

-- Should get reasonable error about unbound ?imp
use :: IO ()
use = print test
