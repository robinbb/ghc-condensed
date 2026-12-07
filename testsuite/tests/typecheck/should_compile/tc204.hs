{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# OPTIONS_GHC -dcore-lint #-}
{-# LANGUAGE ImplicitParams #-}

-- The dict-bindings attached to an IPBinds 
-- need not be in recursive order.  This is
-- a long-standing bug, which lasted up to 
-- and including GHC 6.4.2

module Bug795(foo) where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Bool (Bool)
import Control.Monad (Monad(return))
import Data.Eq (Eq)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Integer, error)

data Arg = E Integer | T Bool deriving (Eq, Show)

foo :: Integer -> [Arg] -> IO String
foo 1 as = do { let ?err = "my custom error"
               ; return (show (firstE as)) }
foo _ _ = error "foo: unexpected arguments"

firstE :: (?err :: String) => [Arg] -> Integer
firstE = error "urk"
