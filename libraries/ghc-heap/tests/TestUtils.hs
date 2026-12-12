{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnliftedFFITypes #-}

module TestUtils
  ( assertEqual,
    assertThat,
    assertStackInvariants,
    getDecodedStack,
    unbox,
  )
where

import Control.Monad ((>>=))

import Data.List ((++))
import Data.Bool (otherwise)
import Control.Monad (Monad)
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((/=), (==)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (error, maybe)

import Control.Monad.IO.Class
import GHC.Exts
import GHC.Exts.Heap
import GHC.Exts.Heap.Closures
import GHC.Exts.Stack.Decode
import GHC.Stack (HasCallStack)
import GHC.Stack.CloneStack
import qualified Data.List.NonEmpty as NE

getDecodedStack :: IO (StackSnapshot, [StackFrame])
getDecodedStack = do
  stack <- cloneMyStack
  stackClosure <- decodeStack stack

  pure (stack, ssc_stack stackClosure)

assertEqual :: (HasCallStack, Monad m, Show a, Eq a) => a -> a -> m ()
assertEqual a b
  | a /= b = error (show a ++ " /= " ++ show b)
  | otherwise = pure ()

assertThat :: (HasCallStack, Monad m) => String -> (a -> Bool) -> a -> m ()
assertThat s f a = if f a then pure () else error s

assertStackInvariants :: (HasCallStack, MonadIO m) => [StackFrame] -> m ()
assertStackInvariants decodedStack =
  assertThat
    "Last frame is stop frame"
    ( \case
        StopFrame info -> tipe info == STOP_FRAME
        _ -> False
    )
    (maybe (error "last: empty list") NE.last (NE.nonEmpty decodedStack))

unbox :: Box -> IO Closure
unbox = getBoxedClosureData
