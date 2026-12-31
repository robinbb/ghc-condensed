-- #3263.  An ignored monadic binding is an error (GHC-81995): a body
-- statement of a do block that discards a non-() result.

module T3263 where

import Prelude

nullM :: IO ()
nullM = return ()

nonNullM :: IO Int
nonNullM = return 10

-- No error
t1 = do
  nonNullM

-- No error
t2 = nonNullM

-- No error
t3 = do
  nullM
  nonNullM

-- Error
t4 = do
  nonNullM
  nullM

-- No error
t5 = do
  _ <- nonNullM
  nullM
