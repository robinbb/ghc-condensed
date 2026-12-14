{-# LANGUAGE CPP #-}
import Control.Monad ((>>=))
import Prelude (fromInteger, maybe, error)
import Data.List ((++))
import Data.Either (Either)
import Control.Monad (Monad(return))
import System.IO (print)
import Control.Concurrent
import Control.Exception
import Foreign

import System.IO (stdout)
import qualified Data.List.NonEmpty as NE

-- !!! Try to get two threads into a knot depending on each other.

-- This should result in the main thread being sent a NonTermination
-- exception (in GHC 5.02, the program is terminated with "no threads
-- to run" instead).

main = do
  _ <- Foreign.newStablePtr stdout
        -- HACK, because when these two threads get blocked on each other,
        -- there's nothing keeping stdout alive so it will get finalized.
        -- SDM 12/3/2004
  let a = maybe (error "last: empty list") NE.last (NE.nonEmpty ([1..10000] ++ [b]))
      b = maybe (error "last: empty list") NE.last (NE.nonEmpty ([2..10000] ++ [a]))
        -- we have to be careful to ensure that the strictness analyser
        -- can't see that a and b are both bottom, otherwise the
        -- simplifier will go to town here, resulting in something like
        -- a = a and b = a.
  _ <- forkIO (print a `catch` \NonTermination -> return ())
        -- we need to catch in the child thread too, because it might
        -- get sent the NonTermination exception first.
  r <- Control.Exception.try (print b)
  print (r :: Either NonTermination ())

