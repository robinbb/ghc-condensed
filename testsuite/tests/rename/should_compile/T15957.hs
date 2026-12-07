{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE NamedFieldPuns #-}
module T15957 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((+)))

data P = P { x :: Int, y :: Int }

g1 P{..} = x + 3 -- x from .. is used
g2 P{x, ..} = x + y -- y from .. is used, even if it's in a weird style

old P{..} | x < 5 = 10
old _ = error "old: unexpected argument"

-- Record wildcards in lets have different scoping rules.. they bring
-- all the identifiers into scope
do_example :: IO Int
do_example = do
  let P{..} = P 1 2
  return $ x + y

let_in_example =
  let P{..} = P 1 2
  in x + 4
