package mfserver.main;
public final class RuntimePaths {
 private RuntimePaths(){}
 public static String path(String name){
  if(name==null)return null;
  if(name.equals("info"))return "data/state/info.ser";
  if(name.equals("fashion"))return "data/state/fashion.ser";
  if(name.equals("columnHashes"))return "data/state/columnHashes.ser";
  if(name.equals("IpHashes"))return "data/state/IpHashes.ser";
  if(name.equals("bad_isp"))return "data/filters/bad_isp.msgpack";
  if(name.equals("bad_words"))return "data/filters/bad_words.msgpack";
  if(name.equals("server.log"))return "logs/server.log";
  return name;
 }
}
