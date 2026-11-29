-- Test that static pointers still work when the users try
-- to unpack StaticPtr fields.
{-# LANGUAGE StaticPointers #-}

import Data.List ((++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))
import Data.Function (($))
import Control.Monad (Monad(return, (>>=)))
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (error)
import GHC.StaticPtr
import T12622_A

g = True

main :: IO ()
main = do
  let T s = sg :: T (Bool -> Bool)
  lookupKey s >>= \f -> print (f True)

lookupKey :: StaticPtr a -> IO a
lookupKey p = unsafeLookupStaticPtr (staticKey p) >>= \case
  Just p -> return $ deRefStaticPtr p
  Nothing -> error $ "couldn't find " ++ show (staticPtrInfo p)
