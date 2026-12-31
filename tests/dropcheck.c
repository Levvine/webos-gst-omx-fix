#include "gstomxaudiodec.h"
#include <stdio.h>
#include <string.h>
static unsigned hits, freed;
static void log_cb(GstDebugCategory*c,GstDebugLevel l,const gchar*file,const gchar*fn,gint line,GObject*o,GstDebugMessage*m,gpointer data){
 if(strstr(file,"gstomxaudiodec.c") && !strcmp(gst_debug_message_get(m),"drop frame for direct media")) {
  if(!hits)printf("hit %s:%d %s\n",file,line,fn);
  hits++;
 }
}
static void released(gpointer data,GstMiniObject*obj){freed++;}
int main(int argc,char**argv){
 setbuf(stdout,NULL);
 if(argc!=2)return 1;
 gst_init(NULL,NULL);
 GError *err=NULL;
 GstPlugin*p=gst_plugin_load_file(argv[1],&err);
 if(!p){puts(err?err->message:"load failure");return 2;}
 printf("plugin %s\n",gst_plugin_get_filename(p));
 if(strcmp(gst_plugin_get_filename(p),argv[1]))return 3;
 GstElement *e=gst_element_factory_make("omxopusdec1",NULL);
 if(!e)return 4;
 GstAudioDecoder *a=GST_AUDIO_DECODER(e);
 GstOMXAudioDec *s=(GstOMXAudioDec*)e;
 GTypeQuery q;
 g_type_query(G_OBJECT_TYPE(e),&q);
 printf("type %s size %u minimum %zu\n",G_OBJECT_TYPE_NAME(e),q.instance_size,sizeof(*s));
 if(q.instance_size<sizeof(*s)|| !s->parent_chain || GST_RTK_APP_TYPE_DIRECTMEDIA!=7)return 5;
 gst_audio_decoder_set_needs_format(a,FALSE);
 gst_segment_init(&a->input_segment,GST_FORMAT_TIME);
 s->app_type=GST_RTK_APP_TYPE_DIRECTMEDIA;
 s->buffer_pull_threshold=0;
 s->check_first_frame=0;
 gst_debug_remove_log_function(gst_debug_log_default);
 gst_debug_add_log_function(log_cb,NULL,NULL);
 gst_debug_set_default_threshold(GST_LEVEL_DEBUG);
 for(unsigned i=0;i<1000;i++){
  s->dm_frame_control_count=11;
  GstBuffer*b=gst_buffer_new_allocate(NULL,8,NULL);
  GST_BUFFER_PTS(b)=i*5*GST_MSECOND;
  GST_BUFFER_DURATION(b)=5*GST_MSECOND;
  gst_mini_object_weak_ref(GST_MINI_OBJECT(b),released,NULL);
  GstFlowReturn r=s->parent_chain(GST_AUDIO_DECODER_SINK_PAD(a),GST_OBJECT(e),b);
  if(r!=GST_FLOW_OK||hits!=i+1){printf("at %u result %d hits %u freed %u\n",i,r,hits,freed);return 6;}
 }
 gst_object_unref(e);gst_object_unref(p);
 printf("drops %u released %u\n",hits,freed);
 return hits!=1000||freed!=1000;
}
