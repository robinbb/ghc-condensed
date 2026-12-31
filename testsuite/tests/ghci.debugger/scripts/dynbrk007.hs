import Prelude
f :: Maybe Int
f = do
   i <- return 1
   _ <- return 2
   _ <- return 3
   return i