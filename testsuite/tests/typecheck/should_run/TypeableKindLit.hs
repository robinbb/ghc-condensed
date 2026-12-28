-- The kind of a type constructor may mention a type literal of each sort.
-- The compiler records it in the constructor's KindRep, and Binary writes
-- it out and reads it back: the kind must show the literal both times.
module Main (main) where

import Prelude (IO, print, (>>))
import Data.Binary (decode, encode)
import Data.Proxy (Proxy(..))
import Type.Reflection (SomeTypeRep(..), someTypeRep, typeRepKind)

data P (c :: k)
data N (a :: P 7)
data S (a :: P "s\233")
data C (a :: P 'x')

kind :: SomeTypeRep -> IO ()
kind (SomeTypeRep r) = print (typeRepKind r)

test :: SomeTypeRep -> IO ()
test r = kind r >> kind (decode (encode r))

main :: IO ()
main = do
  test (someTypeRep (Proxy :: Proxy N))
  test (someTypeRep (Proxy :: Proxy S))
  test (someTypeRep (Proxy :: Proxy C))
