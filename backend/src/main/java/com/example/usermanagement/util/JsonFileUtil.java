package com.example.usermanagement.util;

import com.example.usermanagement.model.User;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

@Component
public class JsonFileUtil {
    
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    @Value("${app.data.path}")
    private String dataFilePath;
    
    private File jsonFile;

    @PostConstruct
    public void init() throws IOException {
        this.jsonFile = new File(dataFilePath);
        if (!this.jsonFile.exists()) {
            File parentDir = this.jsonFile.getParentFile();
            if (parentDir != null && !parentDir.exists()) {
                parentDir.mkdirs();
            }
            ClassPathResource resource = new ClassPathResource("users.json");
            try (InputStream inputStream = resource.getInputStream()) {
                Files.copy(inputStream, this.jsonFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
            }
        }
    }

    public List<User> readUsers() {
        try {
            if (jsonFile.length() == 0) {
                return new ArrayList<>();
            }
            return objectMapper.readValue(jsonFile, new TypeReference<List<User>>() {});
        } catch (IOException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public void writeUsers(List<User> users) {
        try {
            objectMapper.writerWithDefaultPrettyPrinter().writeValue(jsonFile, users);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
