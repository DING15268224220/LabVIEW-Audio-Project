<?xml version='1.0' encoding='UTF-8'?>
<Project Type="Project" LVVersion="25008000">
	<Property Name="NI.LV.All.SaveVersion" Type="Str">25.0</Property>
	<Property Name="NI.LV.All.SourceOnly" Type="Bool">true</Property>
	<Item Name="我的电脑" Type="My Computer">
		<Property Name="server.app.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="server.control.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="server.tcp.enabled" Type="Bool">false</Property>
		<Property Name="server.tcp.port" Type="Int">0</Property>
		<Property Name="server.tcp.serviceName" Type="Str">我的电脑/VI服务器</Property>
		<Property Name="server.tcp.serviceName.default" Type="Str">我的电脑/VI服务器</Property>
		<Property Name="server.vi.callsEnabled" Type="Bool">true</Property>
		<Property Name="server.vi.propertiesEnabled" Type="Bool">true</Property>
		<Property Name="specify.custom.address" Type="Bool">false</Property>
		<Item Name="Main" Type="Folder">
			<Item Name="Main.vi" Type="VI" URL="../Main/Main.vi"/>
		</Item>
		<Item Name="SubVI" Type="Folder">
			<Item Name="Audio_Analyze.vi" Type="VI" URL="../SubVI/Audio_Analyze.vi"/>
			<Item Name="B_Module_Test.vi" Type="VI" URL="../SubVI/B_Module_Test.vi"/>
			<Item Name="Dataset_Build.vi" Type="VI" URL="../SubVI/Dataset_Build.vi"/>
			<Item Name="Evaluate.vi" Type="VI" URL="../SubVI/Evaluate.vi"/>
			<Item Name="Evaluate_Dataset.vi" Type="VI" URL="../SubVI/Evaluate_Dataset.vi"/>
			<Item Name="Feature_Aggregate.vi" Type="VI" URL="../SubVI/Feature_Aggregate.vi"/>
			<Item Name="FFT_Spectrum.vi" Type="VI" URL="../SubVI/FFT_Spectrum.vi"/>
			<Item Name="Frame_Window.vi" Type="VI" URL="../SubVI/Frame_Window.vi"/>
			<Item Name="KNN_Predict.vi" Type="VI" URL="../SubVI/KNN_Predict.vi"/>
			<Item Name="KNN_Search.vi" Type="VI" URL="../SubVI/KNN_Search.vi"/>
			<Item Name="KNN_Train.vi" Type="VI" URL="../SubVI/KNN_Train.vi"/>
			<Item Name="Load_Numeric_Dataset.vi" Type="VI" URL="../SubVI/Load_Numeric_Dataset.vi"/>
			<Item Name="Preprocess.vi" Type="VI" URL="../SubVI/Preprocess.vi"/>
			<Item Name="Save_Result.vi" Type="VI" URL="../SubVI/Save_Result.vi"/>
			<Item Name="Spectral_Features.vi" Type="VI" URL="../SubVI/Spectral_Features.vi"/>
			<Item Name="Time_Features.vi" Type="VI" URL="../SubVI/Time_Features.vi"/>
			<Item Name="To_Mono.vi" Type="VI" URL="../SubVI/To_Mono.vi"/>
			<Item Name="WAV_Load.vi" Type="VI" URL="../SubVI/WAV_Load.vi"/>
		</Item>
		<Item Name="Typedef" Type="Folder">
			<Item Name="AnalysisResult.ctl" Type="VI" URL="../Typedef/AnalysisResult.ctl"/>
			<Item Name="AudioData.ctl" Type="VI" URL="../Typedef/AudioData.ctl"/>
			<Item Name="FeatureVector.ctl" Type="VI" URL="../Typedef/FeatureVector.ctl"/>
			<Item Name="KNNModel.ctl" Type="VI" URL="../Typedef/KNNModel.ctl"/>
			<Item Name="SystemSettings.ctl" Type="VI" URL="../Typedef/SystemSettings.ctl"/>
		</Item>
		<Item Name="AppState.ctl" Type="VI" URL="../Typedef/AppState.ctl"/>
		<Item Name="依赖关系" Type="Dependencies"/>
		<Item Name="程序生成规范" Type="Build"/>
	</Item>
</Project>
