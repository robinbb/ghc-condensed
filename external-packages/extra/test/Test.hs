
module Test(main) where

import TestGen
import TestUtil
import TestCustom

-- Check that we managed to export everything
_unused1 _ = whenJust
_unused2 _ = (&&^)
_unused3 _ = system_
_unused4 _ = word1
_unused5 _ = readFile'
_unused6 x = x :: Seconds


main :: IO ()
main = runTests $ do
    testSetup
    tests
    testCustom
