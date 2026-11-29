module Lib where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.TestSuite

nullt x = Test $ TestInstance
          { run = return $ Finished (Fail "no reason")
          , name = "test " ++ show x
          , tags = []
          , options = []
          , setOption = \_ _-> Left "No Options"
          }
