import Control.Monad ((>>=))
import Prelude (fromInteger, negate)
import Data.Maybe (Maybe(Just))
import Data.Bool (otherwise)
import Data.Function (const)
import Control.Monad (Monad(return))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)
import System.IO (IO)
import Prelude (error)
import Control.Exception as E
import Data.Typeable

throwIfNegative :: Int -> String
throwIfNegative n | n < 0     = error "negative"
                  | otherwise = "no worries"
{-# NOINLINE throwIfNegative #-}

data HUnitFailure = HUnitFailure String deriving (Show,Typeable)
instance Exception HUnitFailure

assertFailure :: String -> a -- Not an IO function!
assertFailure msg = E.throw (HUnitFailure msg)

main :: IO ()
main =
    handleJust errorCalls (const (return ())) (do
        _ <- evaluate (throwIfNegative (-1)) -- Pure expression evaluated in IO
        assertFailure "must throw when given a negative number")
  where errorCalls (ErrorCall _) = Just ()

