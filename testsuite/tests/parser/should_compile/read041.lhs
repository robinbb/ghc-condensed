-- Tests trac #210.

module ShouldCompile where

\begin{code}
  import System.IO (putStrLn)
  main = foo
\end{code}

> foo = putStrLn "Foo"

