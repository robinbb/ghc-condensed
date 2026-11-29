
module Main (main) where

import Control.Applicative (Applicative(pure))
import System.IO (IO)
import Prelude (seq, undefined)

import Complex

badComplex :: Complex 'OpenType
badComplex =
  Complex
    { complexInner =
        OpenComplex
          { openComplexSource = undefined
          }
    }

segFaultTrigger :: IO ()
segFaultTrigger =
  closeComplex badComplex `seq` pure ()

main :: IO ()
main = segFaultTrigger
