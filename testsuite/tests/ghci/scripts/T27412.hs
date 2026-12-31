module T27412 where

import Prelude

foo :: IO ()
foo =
  mapM_ (\(x, y) -> do
      print x
      print y)
    [(True, False)]
