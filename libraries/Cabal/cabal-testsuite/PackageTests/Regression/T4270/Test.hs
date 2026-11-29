module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Lib

import Distribution.TestSuite

tests :: IO [Test]
tests = return [Test bar]
  where
    bar = TestInstance
        { run = return $ Finished run
        , name = "test"
        , tags = []
        , options = []
        , setOption = \_ _ -> Right bar
        }
    run = if foo then Pass else Fail "should pass"
