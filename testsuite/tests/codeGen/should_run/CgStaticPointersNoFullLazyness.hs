{-# LANGUAGE StaticPointers     #-}

-- | A test to use symbols produced by the static form.
module Main(main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Char (Char)
import Data.Function (const, id, ($), (.))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (error)

import Data.Typeable
import GHC.StaticPtr

main :: IO ()
main = do
  lookupKey (static (id . id)) >>= \f -> print $ f (1 :: Int)
  lookupKey (static method :: StaticPtr (Char -> Int)) >>= \f -> print $ f 'a'
  print $ deRefStaticPtr (static g)
  print $ deRefStaticPtr p0 'a'
  print $ deRefStaticPtr (static t_field) $ T 'b'

g :: String
g = "found"

lookupKey :: StaticPtr a -> IO a
lookupKey p = unsafeLookupStaticPtr (staticKey p) >>= \case
  Just p -> return $ deRefStaticPtr p
  Nothing -> error $ "couldn't find " ++ show (staticPtrInfo p)

p0 :: Typeable a => StaticPtr (a -> a)
p0 = static (\x -> x)

data T a = T { t_field :: a }
  deriving Typeable

class C1 a where
  method :: a -> Int

instance C1 Char where
  method = const 0
